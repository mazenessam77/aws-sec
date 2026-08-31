output "account_id" {
  description = "Account Security Hub is enabled in."
  value       = aws_securityhub_account.this.id
}

output "subscribed_standards" {
  description = "Standards subscriptions created."
  value       = sort([for s in aws_securityhub_standards_subscription.this : s.standards_arn])
}
