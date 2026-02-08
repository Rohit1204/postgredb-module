terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    postgresql = {
      source  = "cyrilgdn/postgresql"
      version = "~> 1.22"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

# Get the master database credentials from Secrets Manager
data "aws_secretsmanager_secret" "db_credentials" {
  arn = var.db_secret_arn
}

data "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id = data.aws_secretsmanager_secret.db_credentials.id
}

locals {
  db_credentials = jsondecode(data.aws_secretsmanager_secret_version.db_credentials.secret_string)
  db_host        = local.db_credentials.host
  db_port        = try(local.db_credentials.port, 5432)
  db_username    = local.db_credentials.username
  db_password    = local.db_credentials.password

  # Generate read-only role name if not provided
  readonly_role_name = var.readonly_role_name != null ? var.readonly_role_name : "${var.role_name}_readonly"

  # Generate read-only secret name if not provided
  readonly_secret_name = var.readonly_secret_name != null ? var.readonly_secret_name : "${var.secret_name}_readonly"

  # Use readonly_connection_limit if provided, otherwise use connection_limit
  readonly_connection_limit = var.readonly_connection_limit != null ? var.readonly_connection_limit : var.connection_limit
}

# Generate random password for the main role
resource "random_password" "role_password" {
  length  = var.password_length
  special = true
  # Exclude characters that might cause issues in connection strings
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# Generate random password for the read-only role
resource "random_password" "readonly_role_password" {
  count   = var.read_only ? 1 : 0
  length  = var.password_length
  special = true
  # Exclude characters that might cause issues in connection strings
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# Create or update the PostgreSQL schema
# If schema already exists, Terraform will import/update it instead of creating new
resource "postgresql_schema" "this" {
  name     = var.schema_name
  database = var.database_name
  owner    = local.db_username

  # If schema exists, only update owner if needed
  lifecycle {
    ignore_changes = [name, database]
  }
}

# Create the main PostgreSQL role (with write permissions)
resource "postgresql_role" "this" {
  name             = var.role_name
  password         = random_password.role_password.result
  login            = true
  connection_limit = var.connection_limit

  # Connection details from secret manager
  lifecycle {
    ignore_changes = [password]
  }
}

# Create the read-only PostgreSQL role (only if read_only is true)
resource "postgresql_role" "readonly" {
  count            = var.read_only ? 1 : 0
  name             = local.readonly_role_name
  password         = random_password.readonly_role_password[0].result
  login            = true
  connection_limit = local.readonly_connection_limit


  lifecycle {
    ignore_changes = [password]
  }
}

# Grant permissions to the main role on the schema
# This works for both newly created and existing schemas
resource "postgresql_grant" "schema_permissions" {
  database    = var.database_name
  role        = postgresql_role.this.name
  schema      = var.schema_name
  object_type = "schema"
  privileges  = var.permissions

  depends_on = [
    postgresql_schema.this,
    postgresql_role.this
  ]
}

# Grant USAGE permission to the read-only role on the schema
resource "postgresql_grant" "readonly_schema_permissions" {
  count       = var.read_only ? 1 : 0
  database    = var.database_name
  role        = postgresql_role.readonly[0].name
  schema      = var.schema_name
  object_type = "schema"
  privileges  = ["USAGE"]

  depends_on = [
    postgresql_schema.this,
    postgresql_role.readonly
  ]
}

# Grant SELECT permission on all existing tables in the schema for read-only role
resource "postgresql_grant" "readonly_existing_tables" {
  count    = var.read_only ? 1 : 0
  database = var.database_name
  role     = postgresql_role.readonly[0].name
  schema   = var.schema_name

  privileges  = ["SELECT"]
  object_type = "table"

  depends_on = [
    postgresql_schema.this,
    postgresql_role.readonly
  ]
}

# Grant SELECT and USAGE on all existing sequences in the schema for read-only role
resource "postgresql_grant" "readonly_existing_sequences" {
  count    = var.read_only ? 1 : 0
  database = var.database_name
  role     = postgresql_role.readonly[0].name
  schema   = var.schema_name

  privileges  = ["SELECT", "USAGE"]
  object_type = "sequence"
  depends_on = [
    postgresql_schema.this,
    postgresql_role.readonly
  ]
}

# Grant SELECT permission on future tables for read-only role
resource "postgresql_default_privileges" "readonly_tables" {
  count    = var.read_only ? 1 : 0
  database = var.database_name
  role     = local.db_username
  schema   = var.schema_name
  owner    = local.db_username

  privileges  = ["SELECT"]
  object_type = "table"

  depends_on = [
    postgresql_schema.this,
    postgresql_role.readonly
  ]
}

# Grant SELECT and USAGE on future sequences for read-only role
resource "postgresql_default_privileges" "readonly_sequences" {
  count    = var.read_only ? 1 : 0
  database = var.database_name
  role     = local.db_username
  schema   = var.schema_name
  owner    = local.db_username

  privileges  = ["SELECT", "USAGE"]
  object_type = "sequence"

  depends_on = [
    postgresql_schema.this,
    postgresql_role.readonly
  ]
}

# Store main role credentials in AWS Secrets Manager
resource "aws_secretsmanager_secret" "role_credentials" {
  name                    = var.secret_name
  description             = var.secret_description
  recovery_window_in_days = 7
  kms_key_id              = var.kms_key_id

  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "role_credentials" {
  secret_id = aws_secretsmanager_secret.role_credentials.id
  secret_string = jsonencode({
    username  = var.role_name
    password  = random_password.role_password.result
    host      = local.db_host
    port      = local.db_port
    database  = var.database_name
    schema    = var.schema_name
    engine    = "postgres"
    read_only = false
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}

# Store read-only role credentials in AWS Secrets Manager
resource "aws_secretsmanager_secret" "readonly_role_credentials" {
  count                   = var.read_only ? 1 : 0
  name                    = local.readonly_secret_name
  description             = "${var.secret_description} (Read-Only)"
  recovery_window_in_days = 7
  kms_key_id              = var.kms_key_id

  tags = merge(var.tags, {
    ReadOnly = "true"
  })
}

resource "aws_secretsmanager_secret_version" "readonly_role_credentials" {
  count     = var.read_only ? 1 : 0
  secret_id = aws_secretsmanager_secret.readonly_role_credentials[0].id
  secret_string = jsonencode({
    username  = local.readonly_role_name
    password  = random_password.readonly_role_password[0].result
    host      = local.db_host
    port      = local.db_port
    database  = var.database_name
    schema    = var.schema_name
    engine    = "postgres"
    read_only = true
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}

# Configure PostgreSQL provider
provider "postgresql" {
  host            = local.db_host
  port            = local.db_port
  database        = var.database_name
  username        = local.db_username
  password        = local.db_password
  sslmode         = "require"
  connect_timeout = 15
}