output "role_name" {
  description = "Name of the created PostgreSQL role"
  value       = postgresql_role.this.name
}

output "schema_name" {
  description = "Name of the PostgreSQL schema"
  value       = var.schema_name
}

output "secret_arn" {
  description = "ARN of the Secrets Manager secret containing role credentials"
  value       = aws_secretsmanager_secret.role_credentials.arn
}

output "secret_name" {
  description = "Name of the Secrets Manager secret containing role credentials"
  value       = aws_secretsmanager_secret.role_credentials.name
}

output "database_name" {
  description = "Name of the database"
  value       = var.database_name
}

output "readonly_role_name" {
  description = "Name of the created read-only PostgreSQL role (if read_only is true)"
  value       = var.read_only ? postgresql_role.readonly[0].name : null
}

output "readonly_secret_arn" {
  description = "ARN of the Secrets Manager secret containing read-only role credentials (if read_only is true)"
  value       = var.read_only ? aws_secretsmanager_secret.readonly_role_credentials[0].arn : null
}

output "readonly_secret_name" {
  description = "Name of the Secrets Manager secret containing read-only role credentials (if read_only is true)"
  value       = var.read_only ? aws_secretsmanager_secret.readonly_role_credentials[0].name : null
}