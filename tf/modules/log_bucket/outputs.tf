output "bucket_id" {
  description = "Name of the bucket."
  value       = aws_s3_bucket.this.id
}

output "bucket_arn" {
  description = "ARN of the bucket."
  value       = aws_s3_bucket.this.arn
}

output "baseline_policy_json" {
  description = "Policy statements every consumer should keep, for use as a source document."
  value       = data.aws_iam_policy_document.baseline.json
}
