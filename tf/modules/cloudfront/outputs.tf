output "domain_name" {
  description = "Domain name of the distribution."
  value       = aws_cloudfront_distribution.this.domain_name
}

output "distribution_id" {
  description = "ID of the distribution."
  value       = aws_cloudfront_distribution.this.id
}

output "distribution_arn" {
  description = "ARN of the distribution, for the bucket policy that grants it read access."
  value       = aws_cloudfront_distribution.this.arn
}

output "hosted_zone_id" {
  description = "Hosted zone ID of the distribution, for Route 53 alias records."
  value       = aws_cloudfront_distribution.this.hosted_zone_id
}
