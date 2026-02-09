resource "google_folder" "folder" {
  display_name = var.display_name
  parent       = var.parent
}

resource "google_folder_iam_member" "member" {
  for_each = merge([
    for role, members in var.iam_members_bindings : {
      for member in members : "${role}-${member}" => {
        role   = role
        member = member
      }
    }
  ]...)
  folder = google_folder.folder.name
  role   = each.value.role
  member = each.value.member
}
