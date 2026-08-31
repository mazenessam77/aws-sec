# Infrastructure

Terraform for running this repo on AWS: the React client and the Express API on
EC2 instances behind an Application Load Balancer, with MySQL on RDS.

## Layout

    providers.tf                 provider and backend configuration
    variables.tf                 inputs for the whole stack
    terraform.tfvars             values for a development deployment
    main.tf                      wires the modules together
    outputs.tf                   endpoints and identifiers
    modules/vpc                  network, subnets, NAT
    modules/security             security groups for the load balancer, app and database
    modules/kms                  customer managed key, instantiated for app and for audit
    modules/iam                  instance role and profile
    modules/alb                  load balancer, target group and listeners
    modules/ec2                  launch template, autoscaling group and boot script
    modules/rds                  MySQL instance and its credentials secret
    modules/spa                  private bucket holding the compiled React client
    modules/cloudfront           distribution with an S3 origin and an ALB origin
    scripts/deploy-frontend.sh   builds the client and publishes it to S3
    modules/waf                  web ACL applied at the edge
    modules/log_bucket           hardened, encrypted bucket for audit logs
    modules/cloudtrail           trail and its bucket policy
    modules/config               recorder, delivery channel and managed rules
    modules/guardduty            detector
    modules/securityhub          account, standards and product integrations
    modules/security_automation  EventBridge rules and the Lambda they invoke

## How a request flows

                          internet
                             │
                             ▼
                         CloudFront -> WAF
                        /            \
                 /static/*            /api/*
                    │                    │
                    ▼                    ▼
                   S3                   ALB
                    │                    │
              React SPA              EC2 Express
                                          │
                                          ▼
                                        RDS

CloudFront terminates TLS for viewers and redirects HTTP to HTTPS. The web ACL
is evaluated at the edge before anything reaches either origin.

The client is a static build in a private S3 bucket. CloudFront reads it
through an origin access control, so the bucket has no public access and no
website endpoint. Fingerprinted assets under `/static/*` are cached
aggressively; `index.html` is uploaded with a no-cache header so a deploy takes
effect immediately. Because client side routes are not objects in the bucket,
S3's 403 and 404 responses are rewritten to `/index.html` with a 200.

`/api/*` goes to the load balancer instead, uncached, with the viewer's
headers, cookies and query string intact. The path is passed through unchanged
because Express already serves its routes under `/api/tutorials`. Both halves
share one origin from the browser's point of view, so no CORS handling is
needed.

The load balancer accepts connections only from the CloudFront address ranges,
published as the `com.amazonaws.global.cloudfront.origin-facing` prefix list.
On top of that, CloudFront adds a generated secret header to every origin
request and the listener answers 403 to anything arriving without it, so
finding the load balancer's DNS name is not enough to reach the application.

The instances run only the Express API, under systemd as a non-root user, and
the load balancer talks to it directly on port 8080.

Instances sit in private subnets and reach the internet through a NAT gateway.
The database sits in its own subnets with no route off the VPC in either
direction. Only the load balancer can open connections to the instances, and
only the instances can open connections to the database.

## Detection and compliance

    CloudTrail ─┐
    GuardDuty ──┼-> Security Hub
    AWS Config ─┘

    GuardDuty / Security Hub / Config -> EventBridge -> Lambda -> CloudWatch Logs

CloudTrail records management events across every region to its own bucket.
Config records resource configuration and evaluates the managed rules listed in
`config_managed_rules`. GuardDuty and Config publish findings into Security Hub,
which is subscribed to the AWS Foundational Security Best Practices and CIS
benchmarks.

Three EventBridge rules forward only the events worth attention: GuardDuty
findings at or above `guardduty_severity_threshold`, new HIGH and CRITICAL
Security Hub findings, and resources turning non-compliant. They invoke a Lambda
that normalises each event into one structured log line. The function is
deliberately read-only; its role can write its own log stream and nothing else.

## Encryption

Two customer managed keys, both from the same `kms` module:

- the application key encrypts RDS storage, the EBS root volumes, the database
  credentials secret and the application and Lambda log groups
- the audit key encrypts the CloudTrail and Config buckets and the trail's log
  files

They are separate so that access to the application key does not also grant
access to the record of what happened.

## Credentials

The RDS master password is generated by Terraform and stored in a Secrets
Manager secret alongside the host, port and database name. Instances read it at
boot and write `app/config/db.config.js` from it, so no password appears in the
launch template or in the outputs. The password is still present in state, so
keep state in the encrypted S3 backend rather than on a laptop.

## Adapting the application

The upstream repo is not written for this deployment, so two files are patched
rather than read from configuration:

- `node-express-server/app/config/db.config.js` is regenerated at boot by
  `modules/ec2/user_data.sh.tftpl`, because the app reads its database settings
  from that checked-in file rather than the environment.
- `react-client/src/http-common.js` has its hardcoded `http://localhost:8080/api`
  base URL rewritten to `/api` by `scripts/deploy-frontend.sh` before the build.

Both edits are worth folding into the application itself, as an environment
variable and a build time variable. Until then, changing either file upstream
can break the deployment.

## Usage

    terraform init
    terraform plan
    terraform apply
    ./scripts/deploy-frontend.sh

Terraform builds the infrastructure and starts the API; the bucket is empty
until the deploy script runs, so that second step is what puts the site up. The
script rewrites the API base URL, builds the client, uploads it with the right
cache headers and invalidates the distribution.

`terraform output application_url` gives the address to open. Allow a few
minutes after apply: the instances install packages and start Express before
they pass health checks, and a new distribution takes a while to propagate.
Watch the API in the CloudWatch log group named by
`terraform output log_group_name`.

Before anything beyond a demo: set `cloudfront_aliases` and
`cloudfront_certificate_arn`, because the default CloudFront certificate cannot
enforce a minimum TLS version above 1.0; turn on `db_multi_az` and
`db_deletion_protection`; and enable the S3 backend in `providers.tf`.

The account-level services are behind `enable_cloudtrail`, `enable_config`,
`enable_guardduty`, `enable_securityhub` and `enable_security_automation`. Each
of these is a singleton per account and region, so turn one off if it is already
managed elsewhere rather than letting two owners fight over it.
