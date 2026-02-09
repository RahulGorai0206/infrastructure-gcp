# Shared IAM Group Authentication Module for Cloud SQL
# This module can be used by both MySQL and PostgreSQL instances

# Grant the groups instance-level login rights
resource "google_project_iam_member" "iam_login_groups" {
  for_each = toset(var.iam_group_emails)

  project = var.project_id
  role    = "roles/cloudsql.instanceUser"
  member  = "group:${each.value}"
}

# Grant the groups Cloud SQL client access
resource "google_project_iam_member" "group_proxy_access" {
  for_each = toset(var.iam_group_emails)

  project = var.project_id
  role    = "roles/cloudsql.client"
  member  = "group:${each.value}"
}

# Add IAM groups as Cloud SQL principals
resource "google_sql_user" "iam_group_user" {
  for_each = toset(var.iam_group_emails)

  project  = var.project_id
  instance = var.instance_name
  name     = each.value
  type     = "CLOUD_IAM_GROUP"

  depends_on = [var.instance_dependency]
}
