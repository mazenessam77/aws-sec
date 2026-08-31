data "aws_caller_identity" "current" {}

# Autoscaling attaches the encrypted root volumes, so this role has to be named
# in the key policy of the key those volumes use.
data "aws_iam_role" "autoscaling" {
  name = "AWSServiceRoleForAutoScaling"
}

locals {
  name = "${var.project}-${var.environment}"

  tags = merge(var.tags, {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "terraform"
  })

  log_group_name = "/aws/ec2/${var.project}-${var.environment}"

  # Bucket names are global, so the account id keeps them unique.
  cloudtrail_bucket_name = "${local.name}-cloudtrail-${data.aws_caller_identity.current.account_id}"
  config_bucket_name     = "${local.name}-config-${data.aws_caller_identity.current.account_id}"
  spa_bucket_name        = "${local.name}-client-${data.aws_caller_identity.current.account_id}"

  # CloudFront terminates TLS for viewers. It reaches the origin over HTTPS
  # only when the load balancer itself has a certificate.
  origin_protocol = var.certificate_arn == null ? "http-only" : "https-only"

  # Only findings worth a human's attention reach the function. Everything
  # else stays in Security Hub and Config for later review.
  security_event_patterns = {
    guardduty_finding = {
      description = "GuardDuty findings at or above the configured severity"
      pattern = jsonencode({
        source        = ["aws.guardduty"]
        "detail-type" = ["GuardDuty Finding"]
        detail = {
          severity = [{ numeric = [">=", var.guardduty_severity_threshold] }]
        }
      })
    }

    securityhub_finding = {
      description = "New high and critical Security Hub findings"
      pattern = jsonencode({
        source        = ["aws.securityhub"]
        "detail-type" = ["Security Hub Findings - Imported"]
        detail = {
          findings = {
            Severity    = { Label = ["HIGH", "CRITICAL"] }
            RecordState = ["ACTIVE"]
          }
        }
      })
    }

    config_compliance = {
      description = "Resources that have become non-compliant with a Config rule"
      pattern = jsonencode({
        source        = ["aws.config"]
        "detail-type" = ["Config Rules Compliance Change"]
        detail = {
          messageType = ["ComplianceChangeNotification"]
          newEvaluationResult = {
            complianceType = ["NON_COMPLIANT"]
          }
        }
      })
    }
  }
}

# Shared secret proving to the load balancer that a request came through
# CloudFront. Generated rather than configured so it is never committed.
resource "random_password" "origin_verify" {
  length  = 40
  special = false
}

################################################################################
# Application platform
################################################################################

module "kms" {
  source = "./modules/kms"

  name               = local.name
  description        = "Encryption key for ${local.name} storage, logs and secrets"
  service_principals = ["rds.amazonaws.com", "logs.${var.region}.amazonaws.com", "secretsmanager.amazonaws.com"]
  iam_principal_arns = [data.aws_iam_role.autoscaling.arn]
  tags               = local.tags
}

module "vpc" {
  source = "./modules/vpc"

  name               = local.name
  cidr_block         = var.vpc_cidr
  availability_zones = var.availability_zones
  single_nat_gateway = var.single_nat_gateway
  tags               = local.tags
}

module "security" {
  source = "./modules/security"

  name                   = local.name
  vpc_id                 = module.vpc.vpc_id
  app_port               = var.app_port
  ingress_cidr_blocks    = var.allowed_ingress_cidrs
  restrict_to_cloudfront = var.enable_cloudfront
  enable_https           = var.certificate_arn != null
  tags                   = local.tags
}

module "rds" {
  source = "./modules/rds"

  name                = local.name
  subnet_ids          = module.vpc.database_subnet_ids
  security_group_id   = module.security.db_security_group_id
  instance_class      = var.db_instance_class
  database_name       = var.db_name
  master_username     = var.db_username
  port                = 3306
  multi_az            = var.db_multi_az
  deletion_protection = var.db_deletion_protection
  skip_final_snapshot = var.db_skip_final_snapshot
  kms_key_arn         = module.kms.key_arn
  tags                = local.tags
}

module "iam" {
  source = "./modules/iam"

  name           = local.name
  secret_arns    = [module.rds.secret_arn]
  kms_key_arn    = module.kms.key_arn
  log_group_name = local.log_group_name
  tags           = local.tags
}

module "alb" {
  source = "./modules/alb"

  name                 = local.name
  vpc_id               = module.vpc.vpc_id
  subnet_ids           = module.vpc.public_subnet_ids
  security_group_id    = module.security.alb_security_group_id
  app_port             = var.app_port
  health_check_path    = var.app_health_check_path
  certificate_arn      = var.certificate_arn
  enable_origin_verify = var.enable_cloudfront
  origin_verify_header = var.origin_verify_header
  origin_verify_secret = random_password.origin_verify.result
  tags                 = local.tags
}

module "ec2" {
  source = "./modules/ec2"

  name                  = local.name
  region                = var.region
  subnet_ids            = module.vpc.private_subnet_ids
  security_group_id     = module.security.app_security_group_id
  instance_profile_name = module.iam.instance_profile_name
  target_group_arn      = module.alb.target_group_arn
  instance_type         = var.instance_type
  app_port              = var.app_port
  app_repository_url    = var.app_repository_url
  db_secret_arn         = module.rds.secret_arn
  kms_key_arn           = module.kms.key_arn
  log_group_name        = local.log_group_name
  log_retention_in_days = var.log_retention_in_days
  min_size              = var.min_size
  max_size              = var.max_size
  desired_capacity      = var.desired_capacity
  tags                  = local.tags
}

################################################################################
# Edge
################################################################################

module "waf" {
  source = "./modules/waf"
  count  = var.enable_cloudfront ? 1 : 0

  providers = {
    aws = aws.us_east_1
  }

  name                  = local.name
  managed_rule_groups   = var.waf_managed_rule_groups
  rate_limit            = var.waf_rate_limit
  enable_logging        = var.waf_enable_logging
  log_retention_in_days = var.log_retention_in_days
  tags                  = local.tags
}

module "spa" {
  source = "./modules/spa"

  bucket_name   = local.spa_bucket_name
  force_destroy = var.spa_bucket_force_destroy
  tags          = local.tags
}

module "cloudfront" {
  source = "./modules/cloudfront"
  count  = var.enable_cloudfront ? 1 : 0

  name                   = local.name
  spa_bucket_domain_name = module.spa.bucket_regional_domain_name

  # Only 404 is rewritten to the SPA entry point. Rewriting 403 as well would
  # turn every WAF block into a 200 serving index.html.
  spa_error_codes = [404]

  origin_domain_name        = module.alb.dns_name
  origin_protocol           = local.origin_protocol
  enable_origin_verify      = true
  origin_verify_header      = var.origin_verify_header
  origin_verify_secret      = random_password.origin_verify.result
  aliases                   = var.cloudfront_aliases
  certificate_arn           = var.cloudfront_certificate_arn
  web_acl_arn               = module.waf[0].web_acl_arn
  price_class               = var.cloudfront_price_class
  geo_restriction_type      = var.cloudfront_geo_restriction_type
  geo_restriction_locations = var.cloudfront_geo_restriction_locations
  tags                      = local.tags
}

# Attached here rather than inside either module: the bucket has to exist
# before the distribution can point at it, and the policy needs the finished
# distribution's ARN.
data "aws_iam_policy_document" "spa_bucket" {
  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = [module.spa.bucket_arn, "${module.spa.bucket_arn}/*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }

  dynamic "statement" {
    for_each = var.enable_cloudfront ? [1] : []

    content {
      sid       = "AllowCloudFrontRead"
      effect    = "Allow"
      actions   = ["s3:GetObject"]
      resources = ["${module.spa.bucket_arn}/*"]

      principals {
        type        = "Service"
        identifiers = ["cloudfront.amazonaws.com"]
      }

      condition {
        test     = "StringEquals"
        variable = "AWS:SourceArn"
        values   = [module.cloudfront[0].distribution_arn]
      }
    }
  }

  # Without ListBucket, S3 answers a missing key with 403 rather than 404. The
  # distribution would then have to rewrite 403 to the SPA entry point, which
  # also swallows the 403 that WAF returns when it blocks a request.
  dynamic "statement" {
    for_each = var.enable_cloudfront ? [1] : []

    content {
      sid       = "AllowCloudFrontList"
      effect    = "Allow"
      actions   = ["s3:ListBucket"]
      resources = [module.spa.bucket_arn]

      principals {
        type        = "Service"
        identifiers = ["cloudfront.amazonaws.com"]
      }

      condition {
        test     = "StringEquals"
        variable = "AWS:SourceArn"
        values   = [module.cloudfront[0].distribution_arn]
      }
    }
  }
}

resource "aws_s3_bucket_policy" "spa" {
  bucket = module.spa.bucket_id
  policy = data.aws_iam_policy_document.spa_bucket.json
}

################################################################################
# Audit, detection and compliance
################################################################################

# Audit logs are kept under their own key so a compromise of the application
# key does not also expose the record of what happened.
module "kms_audit" {
  source = "./modules/kms"
  count  = var.enable_cloudtrail || var.enable_config ? 1 : 0

  name        = "${local.name}-audit"
  description = "Encryption key for ${local.name} audit and configuration logs"
  service_principals = [
    "cloudtrail.amazonaws.com",
    "config.amazonaws.com",
    "delivery.logs.amazonaws.com",
  ]
  tags = local.tags
}

module "cloudtrail_bucket" {
  source = "./modules/log_bucket"
  count  = var.enable_cloudtrail ? 1 : 0

  bucket_name     = local.cloudtrail_bucket_name
  kms_key_arn     = module.kms_audit[0].key_arn
  expiration_days = var.audit_log_expiration_days
  force_destroy   = var.audit_bucket_force_destroy
  tags            = local.tags
}

module "cloudtrail" {
  source = "./modules/cloudtrail"
  count  = var.enable_cloudtrail ? 1 : 0

  name                  = "${local.name}-trail"
  bucket_id             = module.cloudtrail_bucket[0].bucket_id
  bucket_arn            = module.cloudtrail_bucket[0].bucket_arn
  baseline_policy_json  = module.cloudtrail_bucket[0].baseline_policy_json
  kms_key_arn           = module.kms_audit[0].key_arn
  is_multi_region_trail = var.cloudtrail_multi_region
  tags                  = local.tags
}

module "config_bucket" {
  source = "./modules/log_bucket"
  count  = var.enable_config ? 1 : 0

  bucket_name     = local.config_bucket_name
  kms_key_arn     = module.kms_audit[0].key_arn
  expiration_days = var.audit_log_expiration_days
  force_destroy   = var.audit_bucket_force_destroy
  tags            = local.tags
}

module "config" {
  source = "./modules/config"
  count  = var.enable_config ? 1 : 0

  name                 = local.name
  bucket_id            = module.config_bucket[0].bucket_id
  bucket_arn           = module.config_bucket[0].bucket_arn
  baseline_policy_json = module.config_bucket[0].baseline_policy_json
  kms_key_arn          = module.kms_audit[0].key_arn
  managed_rules        = var.config_managed_rules
  tags                 = local.tags
}

module "guardduty" {
  source = "./modules/guardduty"
  count  = var.enable_guardduty ? 1 : 0

  name              = local.name
  optional_features = var.guardduty_optional_features
  tags              = local.tags
}

module "securityhub" {
  source = "./modules/securityhub"
  count  = var.enable_securityhub ? 1 : 0

  standards            = var.securityhub_standards
  product_integrations = var.securityhub_product_integrations

  depends_on = [module.guardduty, module.config]
}

module "security_automation" {
  source = "./modules/security_automation"
  count  = var.enable_security_automation ? 1 : 0

  name                  = local.name
  event_patterns        = local.security_event_patterns
  kms_key_arn           = module.kms.key_arn
  log_retention_in_days = var.log_retention_in_days
  tags                  = local.tags
}
