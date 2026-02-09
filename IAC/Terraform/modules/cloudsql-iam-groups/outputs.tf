output "iam_group_users" {
  description = "Map of created IAM group users"
  value       = google_sql_user.iam_group_user
}

output "iam_login_members" {
  description = "Map of IAM login role members"
  value       = google_project_iam_member.iam_login_groups
}

output "proxy_access_members" {
  description = "Map of Cloud SQL client role members"
  value       = google_project_iam_member.group_proxy_access
}
