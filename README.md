# aws-sec

A production-shaped AWS deployment of a small React and Node.js application, built to
demonstrate a defensible architecture rather than the application itself. The app is a
React single-page frontend talking to an Express REST API backed by MySQL. Everything
around it — the network, the edge, the encryption, and the detection stack — is defined
in Terraform under [`tf/`](tf/).

The guiding idea is that nothing the internet touches sits close to the data. Viewers
only ever reach a CloudFront distribution; the load balancer only accepts traffic from
CloudFront; the application servers have no public address; and the database has no route
off the VPC at all.

## Request path

```mermaid
flowchart TD
    U[Internet] --> CF[CloudFront]
    CF --> W[AWS WAF]
    W -->|/static/*, default| S3[(Private S3<br/>React build)]
    W -->|/api/*| ALB[Application Load Balancer]
    ALB --> EC2[EC2 Auto Scaling Group<br/>Express API :8080<br/>private subnets]
    EC2 --> RDS[(RDS MySQL<br/>isolated subnets)]
```

CloudFront terminates TLS and splits traffic by path. The default behaviour and
`/static/*` are served from a private S3 bucket that holds the compiled React build;
CloudFront reads it through an Origin Access Control, so the bucket itself is never
public. `/api/*` is forwarded to the load balancer, uncached.

Two things keep the load balancer from being reachable on its own. Its security group
only admits the published CloudFront address ranges, and CloudFront attaches a generated
secret header that the listener checks before forwarding — any request without it gets a
403. So knowing the load balancer's DNS name is not enough to reach the application.

The Express instances run in private subnets with no public IP, behind a NAT gateway for
outbound access only. MySQL sits in its own isolated subnets whose route table has no
path to the internet in either direction; only the application security group may open a
connection to it.

## Detection and compliance

```mermaid
flowchart TD
    CT[CloudTrail] --> SH[Security Hub]
    GD[GuardDuty] --> SH
    CFG[AWS Config] --> SH
    GD --> EB[EventBridge]
    SH --> EB
    CFG --> EB
    EB --> L[Lambda<br/>summarises findings]
    L --> CW[CloudWatch Logs]
```

CloudTrail records management events to its own encrypted bucket with log file
validation. AWS Config records resource state and evaluates a set of managed rules chosen
for this architecture — encrypted volumes, no public RDS, no public instance IPs, TLS-only
buckets, and so on. GuardDuty watches for threats, and all three feed Security Hub, which
is subscribed to the AWS Foundational Security Best Practices and CIS benchmarks.

Rather than paging on every event, three EventBridge rules forward only what is worth
attention — GuardDuty findings above a severity threshold, new high and critical Security
Hub findings, and resources turning non-compliant — to a small Lambda that normalises each
into a single structured log line. The function is read-only by design; its role can write
its own log stream and nothing else.

## Encryption

Two customer-managed KMS keys, split by purpose so that access to the application key does
not also unlock the record of what happened:

- an application key for RDS storage, the EBS root volumes, the database credentials
  secret, and the application and Lambda log groups
- an audit key for the CloudTrail and Config buckets and the trail's log files

The database master password is generated at apply time and stored in Secrets Manager. The
instances read it at boot, so no credential is ever written into the launch template or
into Terraform output.

## Layout

```
tf/
  main.tf, variables.tf, outputs.tf, providers.tf   root configuration
  terraform.tfvars                                   values for a dev deployment
  scripts/deploy-frontend.sh                         builds and publishes the React client
  modules/
    vpc          network, subnets across two AZs, NAT
    security     security groups for the edge, app and database tiers
    kms          customer-managed key, used for both the app and audit keys
    iam          instance role and profile
    alb          load balancer, target group and listeners
    ec2          launch template, autoscaling group and boot script
    rds          MySQL instance and its credentials secret
    spa          private bucket for the compiled client
    cloudfront   distribution with the S3 and ALB origins
    waf          web ACL with managed rule groups and rate limiting
    log_bucket   hardened, encrypted bucket used for audit logs
    cloudtrail   trail and bucket policy
    config       recorder, delivery channel and managed rules
    guardduty    detector
    securityhub  account, standards and product integrations
    security_automation   EventBridge rules and the Lambda they invoke
```

The application code is unchanged from the original tutorial project: the Express API
lives in [`node-express-server/`](node-express-server/) and the React client in
[`react-client/`](react-client/).

## Deploying

```
cd tf
terraform init
terraform plan
terraform apply
./scripts/deploy-frontend.sh
```

Terraform builds the infrastructure and starts the API. The S3 bucket is empty until the
deploy script runs, so that second step is what puts the frontend up: it rewrites the
client's API base URL to a relative path, builds it, uploads it with the right cache
headers, and invalidates the distribution. `terraform output application_url` gives the
address to open.

Before anything beyond a demo, set an ACM certificate on the distribution so viewers
cannot negotiate TLS 1.0, turn on Multi-AZ and deletion protection for the database, and
move Terraform state to the encrypted S3 backend stubbed out in `providers.tf`.

## Testing the WAF

The web ACL blocks common web attacks at the edge. A blocked request returns HTTP 403; a
normal request carries an `x-powered-by: Express` header, which a blocked one never does.

```
APP='https://<your-distribution>.cloudfront.net'

# SQL injection — blocked (403)
curl -s -o /dev/null -w '%{http_code}\n' "$APP/api/tutorials?id=1%20OR%201%3D1"

# Cross-site scripting — blocked (403)
curl -s -o /dev/null -w '%{http_code}\n' "$APP/api/tutorials?q=%3Cscript%3Ealert(1)%3C/script%3E"

# Path traversal — blocked (403)
curl -s -o /dev/null -w '%{http_code}\n' "$APP/api/tutorials?file=../../../../etc/passwd"

# Normal request — allowed (200)
curl -s -o /dev/null -w '%{http_code}\n' "$APP/api/tutorials"
```

Note that CloudFront custom error responses are distribution-wide. Only a 404 is rewritten
to the SPA entry point for client-side routing; a 403 is passed through unchanged, so a WAF
block stays visible as a 403 instead of being turned into a 200.
