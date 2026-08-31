output "endpoint" {
  description = "Connection endpoint including the port."
  value       = aws_db_instance.this.endpoint
}

output "address" {
  description = "Hostname of the database."
  value       = aws_db_instance.this.address
}

output "port" {
  description = "Port the database listens on."
  value       = aws_db_instance.this.port
}

output "database_name" {
  description = "Name of the application database."
  value       = aws_db_instance.this.db_name
}

output "secret_arn" {
  description = "Secrets Manager ARN holding the database connection details."
  value       = aws_secretsmanager_secret.db.arn
}
