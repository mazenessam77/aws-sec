output "function_name" {
  description = "Name of the security automation function."
  value       = aws_lambda_function.this.function_name
}

output "function_arn" {
  description = "ARN of the security automation function."
  value       = aws_lambda_function.this.arn
}

output "log_group_name" {
  description = "Log group the function writes its summaries to."
  value       = aws_cloudwatch_log_group.lambda.name
}

output "rule_names" {
  description = "EventBridge rules routing events to the function."
  value       = sort([for r in aws_cloudwatch_event_rule.this : r.name])
}
