output "role_name" {
  description = "Name of the application instance role."
  value       = aws_iam_role.app.name
}

output "role_arn" {
  description = "ARN of the application instance role."
  value       = aws_iam_role.app.arn
}

output "instance_profile_name" {
  description = "Instance profile to attach to the application instances."
  value       = aws_iam_instance_profile.app.name
}
