output "recorder_name" {
  description = "Name of the configuration recorder."
  value       = aws_config_configuration_recorder.this.name
}

output "role_arn" {
  description = "ARN of the role AWS Config assumes."
  value       = aws_iam_role.config.arn
}

output "rule_names" {
  description = "Names of the managed rules created."
  value       = sort(keys(var.managed_rules))
}
