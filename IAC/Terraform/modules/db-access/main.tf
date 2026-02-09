locals {
  # Build condition expression with multiple != checks for each writer instance
  writer_instance_checks = length(var.db_writer_instance_names) > 0 ? join(" && ", [for name in var.db_writer_instance_names : "resource.name != 'projects/${var.project_id}/instances/${name}'"]) : ""
  # Build the full condition expression
  ro_condition_expression = length(var.db_writer_instance_names) > 0 ? "resource.type == 'sqladmin.googleapis.com/Instance' && ${local.writer_instance_checks}" : "resource.type == 'sqladmin.googleapis.com/Instance'"
}

# IAP Tunnel Resource Accessor for read-only database groups
resource "google_project_iam_member" "cloudsql_iap_accessor_ro" {
  for_each = toset(var.ro_groups)
  project  = var.project_id
  role     = "roles/iap.tunnelResourceAccessor"
  member   = each.value
}

# Viewer role for all database groups
resource "google_project_iam_member" "cloudsql_viewer_all" {
  for_each = toset(concat(var.rw_groups, var.ro_groups))
  project  = var.project_id
  role     = "roles/viewer"
  member   = each.value
}

# Read-Only Groups (replica only) - CloudSQL Instance User
resource "google_project_iam_member" "cloudsql_ro_instance_user" {
  for_each = toset(var.ro_groups)
  project  = var.project_id
  role     = "roles/cloudsql.instanceUser"
  member   = each.value

  condition {
    title       = "CloudSQL Replica Instance Access"
    description = "Restrict access to Cloud SQL replica instances only"
    expression  = local.ro_condition_expression
  }
}

# Read-Only Groups (replica only) - CloudSQL Client
resource "google_project_iam_member" "cloudsql_ro_client" {
  for_each = toset(var.ro_groups)
  project  = var.project_id
  role     = "roles/cloudsql.client"
  member   = each.value

  condition {
    title       = "CloudSQL Replica Instance Access"
    description = "Restrict CloudSQL Client access to Cloud SQL replica instances only"
    expression  = local.ro_condition_expression
  }
}

# Read-Write Groups (all instances) - Organization level
resource "google_project_iam_member" "cloudsql_rw_all" {
  for_each = toset(var.rw_groups)
  project  = var.project_id
  role     = "roles/cloudsql.instanceUser"
  member   = each.value
}

