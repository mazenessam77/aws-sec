project     = "react-express-mysql"
environment = "dev"
region      = "us-east-1"

availability_zones = ["us-east-1a", "us-east-1b"]
vpc_cidr           = "10.0.0.0/16"
single_nat_gateway = true

app_port              = 8080
app_health_check_path = "/"
app_repository_url    = "https://github.com/bezkoder/react-express-mysql.git"

instance_type    = "t3.small"
min_size         = 1
max_size         = 3
desired_capacity = 2

db_instance_class      = "db.t3.micro"
db_name                = "testdb"
db_username            = "admin"
db_multi_az            = false
db_deletion_protection = false
db_skip_final_snapshot = true

log_retention_in_days = 14

# Only consulted when enable_cloudfront is false. With CloudFront in front the
# load balancer accepts traffic from the CloudFront prefix list instead.
allowed_ingress_cidrs = ["0.0.0.0/0"]

# Edge
enable_cloudfront      = true
cloudfront_price_class = "PriceClass_100"
waf_rate_limit         = 2000

# Audit, detection and compliance.
# The account already has an unrelated trail, production-audit-trail, delivering
# unencrypted to a shared bucket. This creates a second, KMS encrypted trail and
# leaves that one alone. Set to false to rely on the existing trail instead.
enable_cloudtrail          = true
enable_config              = true
enable_guardduty           = true
enable_securityhub         = true
enable_security_automation = true

audit_log_expiration_days = 365

# certificate_arn = "arn:aws:acm:us-east-1:111122223333:certificate/00000000-0000-0000-0000-000000000000"
