# PostgreSQL Schema and Role Terraform Module

This module creates PostgreSQL schemas and roles, grants permissions, and stores credentials in AWS Secrets Manager.

## Features

- Creates PostgreSQL schemas (optional)
- Creates PostgreSQL roles with randomly generated passwords
- Grants permissions to roles on schemas
- Stores credentials in AWS Secrets Manager
- Retrieves master database credentials from existing Secrets Manager secret

## Usage
