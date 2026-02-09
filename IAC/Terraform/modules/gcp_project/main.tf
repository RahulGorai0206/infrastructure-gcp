resource "google_project" "project" {
  name            = var.name
  project_id      = var.project_id
  billing_account = var.billing_account_id
  folder_id       = var.folder_id != "" ? var.folder_id : null
  org_id          = var.org_id != "" ? var.org_id : null

  labels = var.labels
}

resource "google_project_iam_member" "member" {
  for_each = merge([
    for role, members in var.iam_members_bindings : {
      for member in members : "${role}-${member}" => {
        role   = role
        member = member
      }
    }
  ]...)
  project = google_project.project.project_id
  role    = each.value.role
  member  = each.value.member
}

# Tag Key - Created for each project (conditional)
resource "google_tags_tag_key" "environment_tag_key" {
  count       = var.enable_tagging ? 1 : 0
  parent      = google_project.project.id
  short_name  = "environment"
  description = "Deployment Environment"
}

# Tag Value - Created for each project (conditional)
resource "google_tags_tag_value" "environment_tag_value" {
  count       = var.enable_tagging ? 1 : 0
  parent      = google_tags_tag_key.environment_tag_key[0].id
  short_name  = var.env_tag
  description = "${var.name} ${var.env_tag} environment"
}

# Tag Binding - Binds the tag value to the project (conditional)
resource "google_tags_tag_binding" "environment_tag_binding" {
  count     = var.enable_tagging ? 1 : 0
  parent    = "//cloudresourcemanager.googleapis.com/projects/${google_project.project.number}"
  tag_value = "tagValues/${google_tags_tag_value.environment_tag_value[0].name}"
}

# Create custom IAM roles for this project
resource "google_project_iam_custom_role" "custom_roles" {
  for_each = { for role in var.custom_roles : role.role_id => role }

  project     = google_project.project.project_id
  role_id     = each.value.role_id
  title       = each.value.title
  description = each.value.description
  permissions = each.value.permissions
}

# Bind custom roles to project members
resource "google_project_iam_member" "custom_role_members" {
  for_each = merge([
    for role, members in var.custom_role_bindings : {
      for member in members : "${role}-${member}" => {
        role   = role
        member = member
      }
    }
  ]...)

  project = google_project.project.project_id
  role    = each.value.role
  member  = each.value.member
}
