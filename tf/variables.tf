variable "project" {
  description = "Project name used as the prefix for every resource."
  type        = string
  default     = "react-express-mysql"
}

variable "environment" {
  description = "Deployment environment, for example dev, staging or prod."
  type        = string
  default     = "dev"
}

variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "availability_zones" {
  description = "Availability zones used for subnets."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "single_nat_gateway" {
  description = "Use one NAT gateway instead of one per availability zone."
  type        = bool
  default     = true
}

variable "app_port" {
  description = "Port the Express server listens on and the load balancer targets."
  type        = number
  default     = 8080
}

variable "app_health_check_path" {
  description = "Path the load balancer polls for health."
  type        = string
  default     = "/"
}

variable "app_repository_url" {
  description = "Git repository cloned onto the instances at boot."
  type        = string
  default     = "https://github.com/bezkoder/react-express-mysql.git"
}

variable "allowed_ingress_cidrs" {
  description = "CIDR blocks allowed to reach the load balancer."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "certificate_arn" {
  description = "ACM certificate ARN. When set, the load balancer terminates TLS and redirects HTTP."
  type        = string
  default     = null
}

variable "instance_type" {
  description = "Instance type for the application tier."
  type        = string
  default     = "t3.small"
}

variable "min_size" {
  description = "Minimum number of application instances."
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of application instances."
  type        = number
  default     = 3
}

variable "desired_capacity" {
  description = "Starting number of application instances."
  type        = number
  default     = 2
}

variable "db_instance_class" {
  description = "Instance class for the MySQL database."
  type        = string
  default     = "db.t3.micro"
}

variable "db_name" {
  description = "Name of the application database."
  type        = string
  default     = "testdb"
}

variable "db_username" {
  description = "Master username for the database."
  type        = string
  default     = "admin"
}

variable "db_multi_az" {
  description = "Run a database standby in a second availability zone."
  type        = bool
  default     = false
}

variable "db_deletion_protection" {
  description = "Block accidental deletion of the database."
  type        = bool
  default     = true
}

variable "db_skip_final_snapshot" {
  description = "Skip the final snapshot when the database is destroyed."
  type        = bool
  default     = false
}

variable "log_retention_in_days" {
  description = "How long application logs are kept in CloudWatch."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Extra tags merged into the default tag set."
  type        = map(string)
  default     = {}
}

################################################################################
# Edge: CloudFront and WAF
################################################################################

variable "enable_cloudfront" {
  description = "Put CloudFront and WAF in front of the load balancer and restrict the load balancer to CloudFront."
  type        = bool
  default     = true
}

variable "origin_verify_header" {
  description = "Header CloudFront adds so the load balancer can tell its requests apart from direct ones."
  type        = string
  default     = "X-Origin-Verify"
}

variable "cloudfront_aliases" {
  description = "Alternate domain names for the distribution. Requires cloudfront_certificate_arn."
  type        = list(string)
  default     = []
}

variable "cloudfront_certificate_arn" {
  description = "ACM certificate in us-east-1 covering cloudfront_aliases."
  type        = string
  default     = null
}

variable "cloudfront_price_class" {
  description = "Edge locations the distribution uses."
  type        = string
  default     = "PriceClass_100"
}

variable "cloudfront_geo_restriction_type" {
  description = "none, whitelist or blacklist."
  type        = string
  default     = "none"
}

variable "cloudfront_geo_restriction_locations" {
  description = "Country codes the geo restriction applies to."
  type        = list(string)
  default     = []
}

variable "spa_bucket_force_destroy" {
  description = "Allow Terraform to delete the client bucket while it still holds a build."
  type        = bool
  default     = true
}

variable "waf_managed_rule_groups" {
  description = "AWS managed rule groups applied at the edge, keyed by a short label."
  type = map(object({
    name     = string
    priority = number
  }))
  default = {
    IpReputation  = { name = "AWSManagedRulesAmazonIpReputationList", priority = 1 }
    CommonRuleSet = { name = "AWSManagedRulesCommonRuleSet", priority = 2 }
    KnownBadInput = { name = "AWSManagedRulesKnownBadInputsRuleSet", priority = 3 }
    SqlInjection  = { name = "AWSManagedRulesSQLiRuleSet", priority = 4 }
  }
}

variable "waf_rate_limit" {
  description = "Requests allowed from one address over five minutes before blocking."
  type        = number
  default     = 2000
}

variable "waf_enable_logging" {
  description = "Send WAF request logs to CloudWatch Logs."
  type        = bool
  default     = true
}

################################################################################
# Audit, detection and compliance
################################################################################

variable "enable_cloudtrail" {
  description = "Create a CloudTrail trail with its own encrypted bucket."
  type        = bool
  default     = true
}

variable "cloudtrail_multi_region" {
  description = "Record events from every region rather than only this one."
  type        = bool
  default     = true
}

variable "enable_config" {
  description = "Enable AWS Config with a recorder, delivery channel and managed rules."
  type        = bool
  default     = true
}

variable "enable_guardduty" {
  description = "Enable Amazon GuardDuty in this region."
  type        = bool
  default     = true
}

variable "enable_securityhub" {
  description = "Enable AWS Security Hub and subscribe to standards."
  type        = bool
  default     = true
}

variable "enable_security_automation" {
  description = "Create the EventBridge rules and the Lambda that summarises security events."
  type        = bool
  default     = true
}

variable "audit_log_expiration_days" {
  description = "Age at which audit and configuration log objects are deleted."
  type        = number
  default     = 365
}

variable "audit_bucket_force_destroy" {
  description = "Allow Terraform to delete audit buckets that still hold objects."
  type        = bool
  default     = false
}

variable "guardduty_optional_features" {
  description = "Chargeable GuardDuty features to enable, as a map of feature name to enabled flag."
  type        = map(bool)
  default     = {}
}

variable "guardduty_severity_threshold" {
  description = "Lowest GuardDuty finding severity that reaches the Lambda. 4 is medium, 7 is high."
  type        = number
  default     = 4
}

variable "securityhub_standards" {
  description = "Standards to subscribe to, as the path following the region prefix in the standards ARN."
  type        = map(string)
  default = {
    aws_foundational = "aws-foundational-security-best-practices/v/1.0.0"
    cis              = "cis-aws-foundations-benchmark/v/3.0.0"
  }
}

variable "securityhub_product_integrations" {
  description = "AWS product integrations Security Hub ingests findings from."
  type        = map(string)
  default = {
    guardduty = "guardduty"
    config    = "config"
  }
}

variable "config_managed_rules" {
  description = "Managed Config rules to create, as a map of rule name to source identifier."
  type        = map(string)
  default = {
    rds-storage-encrypted             = "RDS_STORAGE_ENCRYPTED"
    rds-instance-public-access-check  = "RDS_INSTANCE_PUBLIC_ACCESS_CHECK"
    encrypted-volumes                 = "ENCRYPTED_VOLUMES"
    ec2-instance-no-public-ip         = "EC2_INSTANCE_NO_PUBLIC_IP"
    restricted-ssh                    = "INCOMING_SSH_DISABLED"
    vpc-default-security-group-closed = "VPC_DEFAULT_SECURITY_GROUP_CLOSED"
    s3-bucket-public-read-prohibited  = "S3_BUCKET_PUBLIC_READ_PROHIBITED"
    s3-bucket-public-write-prohibited = "S3_BUCKET_PUBLIC_WRITE_PROHIBITED"
    s3-bucket-ssl-requests-only       = "S3_BUCKET_SSL_REQUESTS_ONLY"
    s3-bucket-sse-enabled             = "S3_BUCKET_SERVER_SIDE_ENCRYPTION_ENABLED"
    cloudtrail-enabled                = "CLOUD_TRAIL_ENABLED"
    cloudtrail-log-file-validation    = "CLOUD_TRAIL_LOG_FILE_VALIDATION_ENABLED"
    alb-drop-invalid-headers          = "ALB_HTTP_DROP_INVALID_HEADER_ENABLED"
    guardduty-enabled-centralized     = "GUARDDUTY_ENABLED_CENTRALIZED"
  }
}
