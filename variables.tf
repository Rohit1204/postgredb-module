variable "schema_name" {
  description = "Name of the PostgreSQL schema to create or update"
  type        = string
}

variable "role_name" {
  description = "Name of the PostgreSQL role to create"
  type        = string
}

variable "database_name" {
  description = "Name of the target database"
  type        = string
}

variable "db_secret_arn" {
  description = "ARN of the secret manager secret containing the master database credentials (from Aurora PostgreSQL)"
  type        = string
}

variable "secret_name" {
  description = "Name for the secret manager secret that will store the role credentials"
  type        = string
}

variable "secret_description" {
  description = "Description for the secret manager secret"
  type        = string
  default     = "PostgreSQL role credentials"
}

variable "permissions" {
  description = "List of permissions to grant to the role on the schema (e.g., ['USAGE', 'CREATE', 'ALL'])"
  type        = list(string)
  default     = ["USAGE", "CREATE"]
}

variable "connection_limit" {
  description = "Connection limit for the PostgreSQL role (default is -1 for unlimited)"
  type        = number
  default     = -1
}

variable "readonly_connection_limit" {
  description = "Maximum number of concurrent connections for the read-only role. -1 means unlimited. If not provided, uses connection_limit value"
  type        = number
  default     = null
}

variable "read_only" {
  description = "If true, creates an additional read-only role with SELECT permissions on all tables in the schema"
  type        = bool
  default     = false
}

variable "readonly_role_name" {
  description = "Name for the read-only role. If not provided, defaults to '{role_name}_readonly'"
  type        = string
  default     = null
}

variable "readonly_secret_name" {
  description = "Name for the secret manager secret that will store the read-only role credentials. If not provided, defaults to '{secret_name}_readonly'"
  type        = string
  default     = null
}

variable "password_length" {
  description = "Length of the randomly generated password"
  type        = number
  default     = 32
}

variable "tags" {
  description = "Tags to apply to the secret manager secret"
  type        = map(string)
  default     = {}
}

variable "kms_key_id" {
  description = "KMS key ID for encrypting the secret (optional)"
  type        = string
  default     = null
}