# Organization Module - Migrated from Pulumi ResourceManager
# Handles GCP folders, projects, and basic IAM bindings

variable "organization_id" {
  description = "GCP Organization ID"
  type        = string
}

variable "billing_account_id" {
  description = "GCP Billing Account ID"
  type        = string
}

variable "folders" {
  description = "List of folders to create"
  type = list(object({
    name         = string
    display_name = string
    parent       = string
    bindings = optional(list(object({
      roles   = list(string)
      members = list(string)
    })), [])
  }))
  default = []
}

variable "projects" {
  description = "List of projects to create"
  type = list(object({
    name            = string
    project_id      = string
    billing_account = string
    folder_id       = string
    team            = optional(string)
    environment     = optional(string)
    bindings = optional(list(object({
      roles   = list(string)
      members = list(string)
    })), [])
  }))
  default = []
}

variable "organization_iam_members_bindings" {
  description = "Organization-level IAM bindings"
  type        = map(list(string))
  default     = {}
}

# Create folders
resource "google_folder" "folders" {
  for_each = { for folder in var.folders : folder.name => folder }

  display_name = each.value.display_name
  parent       = each.value.parent
}

# Create projects with proper folder references
resource "google_project" "projects" {
  for_each = { for project in var.projects : project.project_id => project }

  name            = each.value.name
  project_id      = each.value.project_id
  billing_account = each.value.billing_account
  folder_id       = google_folder.folders[each.value.folder_id].id

  labels = merge(
    each.value.team != null ? { team = each.value.team } : {},
    each.value.environment != null ? { environment = each.value.environment } : {}
  )
}

# Create folder IAM bindings
resource "google_folder_iam_binding" "folder_bindings" {
  for_each = {
    for binding in flatten([
      for folder in var.folders : [
        for binding in folder.bindings : [
          for role in binding.roles : {
            folder_name = folder.name
            role        = role
            members     = binding.members
          }
        ]
      ]
    ]) : "${binding.folder_name}-${binding.role}" => binding...
  }

  folder  = google_folder.folders[each.value[0].folder_name].name
  role    = each.value[0].role
  members = flatten([for binding in each.value : binding.members])
}

# Create project IAM bindings
resource "google_project_iam_binding" "project_bindings" {
  for_each = {
    for binding in flatten([
      for project in var.projects : [
        for binding in project.bindings : [
          for role in binding.roles : {
            project_id = project.project_id
            role       = role
            members    = binding.members
          }
        ]
      ]
    ]) : "${binding.project_id}-${binding.role}" => binding...
  }

  project = google_project.projects[each.value[0].project_id].project_id
  role    = each.value[0].role
  members = flatten([for binding in each.value : binding.members])
}
# Create organization IAM members
resource "google_organization_iam_member" "organization_members" {
  for_each = merge([
    for role, members in var.organization_iam_members_bindings : {
      for member in members : "${role}-${member}" => {
        role   = role
        member = member
      }
    }
  ]...)

  org_id = var.organization_id
  role   = each.value.role
  member = each.value.member
}