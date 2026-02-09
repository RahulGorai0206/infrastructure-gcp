output "project_id" {
  description = "The project ID"
  value       = google_project.project.project_id
}

output "name" {
  description = "The project name"
  value       = google_project.project.name
}

output "number" {
  description = "The project number"
  value       = google_project.project.number
}

output "project" {
  description = "The created project resource"
  value       = google_project.project
}

output "tag_key" {
  description = "The created tag key resource"
  value       = google_tags_tag_key.environment_tag_key
}

output "tag_value" {
  description = "The created tag value resource"
  value       = google_tags_tag_value.environment_tag_value
}

output "tag_binding" {
  description = "The created tag binding resource"
  value       = google_tags_tag_binding.environment_tag_binding
}

output "custom_roles" {
  description = "The created custom IAM roles"
  value       = google_project_iam_custom_role.custom_roles
}

output "custom_role_names" {
  description = "Names of the created custom IAM roles"
  value       = [for role in google_project_iam_custom_role.custom_roles : role.name]
}

output "custom_role_ids" {
  description = "IDs of the created custom IAM roles"
  value       = [for role in google_project_iam_custom_role.custom_roles : role.role_id]
}
