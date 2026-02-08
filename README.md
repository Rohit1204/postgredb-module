## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 5.0 |
| <a name="requirement_postgresql"></a> [postgresql](#requirement\_postgresql) | ~> 1.22 |
| <a name="requirement_random"></a> [random](#requirement\_random) | ~> 3.6 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.100.0 |
| <a name="provider_postgresql"></a> [postgresql](#provider\_postgresql) | 1.26.0 |
| <a name="provider_random"></a> [random](#provider\_random) | 3.8.1 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_secretsmanager_secret.readonly_role_credentials](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret.role_credentials](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret_version.readonly_role_credentials](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [aws_secretsmanager_secret_version.role_credentials](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [postgresql_default_privileges.readonly_sequences](https://registry.terraform.io/providers/cyrilgdn/postgresql/latest/docs/resources/default_privileges) | resource |
| [postgresql_default_privileges.readonly_tables](https://registry.terraform.io/providers/cyrilgdn/postgresql/latest/docs/resources/default_privileges) | resource |
| [postgresql_grant.readonly_existing_sequences](https://registry.terraform.io/providers/cyrilgdn/postgresql/latest/docs/resources/grant) | resource |
| [postgresql_grant.readonly_existing_tables](https://registry.terraform.io/providers/cyrilgdn/postgresql/latest/docs/resources/grant) | resource |
| [postgresql_grant.readonly_schema_permissions](https://registry.terraform.io/providers/cyrilgdn/postgresql/latest/docs/resources/grant) | resource |
| [postgresql_grant.schema_permissions](https://registry.terraform.io/providers/cyrilgdn/postgresql/latest/docs/resources/grant) | resource |
| [postgresql_role.readonly](https://registry.terraform.io/providers/cyrilgdn/postgresql/latest/docs/resources/role) | resource |
| [postgresql_role.this](https://registry.terraform.io/providers/cyrilgdn/postgresql/latest/docs/resources/role) | resource |
| [postgresql_schema.this](https://registry.terraform.io/providers/cyrilgdn/postgresql/latest/docs/resources/schema) | resource |
| [random_password.readonly_role_password](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [random_password.role_password](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [aws_secretsmanager_secret.db_credentials](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/secretsmanager_secret) | data source |
| [aws_secretsmanager_secret_version.db_credentials](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/secretsmanager_secret_version) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_connection_limit"></a> [connection\_limit](#input\_connection\_limit) | Connection limit for the PostgreSQL role (default is -1 for unlimited) | `number` | `-1` | no |
| <a name="input_database_name"></a> [database\_name](#input\_database\_name) | Name of the target database | `string` | n/a | yes |
| <a name="input_db_secret_arn"></a> [db\_secret\_arn](#input\_db\_secret\_arn) | ARN of the secret manager secret containing the master database credentials (from Aurora PostgreSQL) | `string` | n/a | yes |
| <a name="input_kms_key_id"></a> [kms\_key\_id](#input\_kms\_key\_id) | KMS key ID for encrypting the secret (optional) | `string` | `null` | no |
| <a name="input_password_length"></a> [password\_length](#input\_password\_length) | Length of the randomly generated password | `number` | `32` | no |
| <a name="input_permissions"></a> [permissions](#input\_permissions) | List of permissions to grant to the role on the schema (e.g., ['USAGE', 'CREATE', 'ALL']) | `list(string)` | <pre>[<br/>  "USAGE",<br/>  "CREATE"<br/>]</pre> | no |
| <a name="input_read_only"></a> [read\_only](#input\_read\_only) | If true, creates an additional read-only role with SELECT permissions on all tables in the schema | `bool` | `false` | no |
| <a name="input_readonly_connection_limit"></a> [readonly\_connection\_limit](#input\_readonly\_connection\_limit) | Maximum number of concurrent connections for the read-only role. -1 means unlimited. If not provided, uses connection\_limit value | `number` | `null` | no |
| <a name="input_readonly_role_name"></a> [readonly\_role\_name](#input\_readonly\_role\_name) | Name for the read-only role. If not provided, defaults to '{role\_name}\_readonly' | `string` | `null` | no |
| <a name="input_readonly_secret_name"></a> [readonly\_secret\_name](#input\_readonly\_secret\_name) | Name for the secret manager secret that will store the read-only role credentials. If not provided, defaults to '{secret\_name}\_readonly' | `string` | `null` | no |
| <a name="input_role_name"></a> [role\_name](#input\_role\_name) | Name of the PostgreSQL role to create | `string` | n/a | yes |
| <a name="input_schema_name"></a> [schema\_name](#input\_schema\_name) | Name of the PostgreSQL schema to create or update | `string` | n/a | yes |
| <a name="input_secret_description"></a> [secret\_description](#input\_secret\_description) | Description for the secret manager secret | `string` | `"PostgreSQL role credentials"` | no |
| <a name="input_secret_name"></a> [secret\_name](#input\_secret\_name) | Name for the secret manager secret that will store the role credentials | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to apply to the secret manager secret | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_database_name"></a> [database\_name](#output\_database\_name) | Name of the database |
| <a name="output_readonly_role_name"></a> [readonly\_role\_name](#output\_readonly\_role\_name) | Name of the created read-only PostgreSQL role (if read\_only is true) |
| <a name="output_readonly_secret_arn"></a> [readonly\_secret\_arn](#output\_readonly\_secret\_arn) | ARN of the Secrets Manager secret containing read-only role credentials (if read\_only is true) |
| <a name="output_readonly_secret_name"></a> [readonly\_secret\_name](#output\_readonly\_secret\_name) | Name of the Secrets Manager secret containing read-only role credentials (if read\_only is true) |
| <a name="output_role_name"></a> [role\_name](#output\_role\_name) | Name of the created PostgreSQL role |
| <a name="output_schema_name"></a> [schema\_name](#output\_schema\_name) | Name of the PostgreSQL schema |
| <a name="output_secret_arn"></a> [secret\_arn](#output\_secret\_arn) | ARN of the Secrets Manager secret containing role credentials |
| <a name="output_secret_name"></a> [secret\_name](#output\_secret\_name) | Name of the Secrets Manager secret containing role credentials |
