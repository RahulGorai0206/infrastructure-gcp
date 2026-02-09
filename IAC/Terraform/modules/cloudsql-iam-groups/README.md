# Cloud SQL IAM Groups Module

This module provides reusable IAM group authentication for Cloud SQL instances (both MySQL and PostgreSQL).

## Features

- Creates IAM group database users
- Grants necessary IAM roles for authentication
- Works with both MySQL and PostgreSQL instances
- Supports multiple IAM groups

## Usage

```hcl
module "database_iam_groups" {
  source = "../../modules/cloudsql-iam-groups"
  
  project_id        = var.project_id
  instance_name     = google_sql_database_instance.default.name
  iam_group_emails  = var.iam_group_emails
  instance_dependency = google_sql_database_instance.default
}
```

## Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| project_id | The Google Cloud project ID | string | - |
| instance_name | The Cloud SQL instance name | string | - |
| iam_group_emails | List of IAM group emails | list(string) | [] |
| instance_dependency | Dependency on the Cloud SQL instance | any | null |

## Outputs

| Name | Description |
|------|-------------|
| iam_group_users | Map of created IAM group users |
| iam_login_members | Map of IAM login role members |
| proxy_access_members | Map of Cloud SQL client role members |
