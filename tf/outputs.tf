output "application_url" {
  description = "URL the application is served from."
  value = var.enable_cloudfront ? (
    length(var.cloudfront_aliases) > 0 ? "https://${var.cloudfront_aliases[0]}" : "https://${module.cloudfront[0].domain_name}"
  ) : "${var.certificate_arn == null ? "http" : "https"}://${module.alb.dns_name}"
}

output "cloudfront_domain_name" {
  description = "Domain name of the CloudFront distribution."
  value       = var.enable_cloudfront ? module.cloudfront[0].domain_name : null
}

output "cloudfront_distribution_id" {
  description = "ID of the CloudFront distribution, for cache invalidations."
  value       = var.enable_cloudfront ? module.cloudfront[0].distribution_id : null
}

output "spa_bucket" {
  description = "Bucket the compiled React client is uploaded to."
  value       = module.spa.bucket_id
}

output "waf_web_acl_arn" {
  description = "ARN of the WAF web ACL attached to the distribution."
  value       = var.enable_cloudfront ? module.waf[0].web_acl_arn : null
}

output "alb_dns_name" {
  description = "Public DNS name of the load balancer."
  value       = module.alb.dns_name
}

output "alb_zone_id" {
  description = "Hosted zone ID of the load balancer, for Route 53 alias records."
  value       = module.alb.zone_id
}

output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = module.vpc.private_subnet_ids
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = module.vpc.public_subnet_ids
}

output "db_endpoint" {
  description = "Connection endpoint for the MySQL instance."
  value       = module.rds.endpoint
}

output "db_secret_arn" {
  description = "Secrets Manager ARN holding the database credentials."
  value       = module.rds.secret_arn
}

output "autoscaling_group_name" {
  description = "Name of the application autoscaling group."
  value       = module.ec2.autoscaling_group_name
}

output "log_group_name" {
  description = "CloudWatch log group receiving application logs."
  value       = module.ec2.log_group_name
}

output "kms_key_arn" {
  description = "ARN of the customer managed KMS key used by the application."
  value       = module.kms.key_arn
}

output "audit_kms_key_arn" {
  description = "ARN of the customer managed KMS key used for audit and configuration logs."
  value       = length(module.kms_audit) > 0 ? module.kms_audit[0].key_arn : null
}

output "cloudtrail_bucket" {
  description = "Bucket CloudTrail delivers to."
  value       = var.enable_cloudtrail ? module.cloudtrail_bucket[0].bucket_id : null
}

output "config_bucket" {
  description = "Bucket AWS Config delivers configuration history to."
  value       = var.enable_config ? module.config_bucket[0].bucket_id : null
}

output "guardduty_detector_id" {
  description = "ID of the GuardDuty detector."
  value       = var.enable_guardduty ? module.guardduty[0].detector_id : null
}

output "security_automation_function" {
  description = "Lambda summarising security and configuration events."
  value       = var.enable_security_automation ? module.security_automation[0].function_name : null
}

output "security_automation_log_group" {
  description = "Log group where security event summaries are written."
  value       = var.enable_security_automation ? module.security_automation[0].log_group_name : null
}
