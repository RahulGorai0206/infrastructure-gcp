output "folder_ids" {
  description = "Map of folder names to folder IDs"
  value       = { for name, folder in google_folder.folders : name => folder.id }
}

output "folder_names" {
  description = "List of folder names"
  value       = [for folder in google_folder.folders : folder.display_name]
}

output "project_ids" {
  description = "Map of project names to project IDs"
  value       = { for project_id, project in google_project.projects : project_id => project.project_id }
}

output "project_names" {
  description = "List of project names"
  value       = [for project in google_project.projects : project.name]
}

output "project_numbers" {
  description = "Map of project names to project numbers"
  value       = { for project_id, project in google_project.projects : project_id => project.number }
} 