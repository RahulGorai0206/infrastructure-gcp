module "google_tags" {
  source = "../../../../modules/tags"

  organization_id = var.organization_id
  project_id      = var.project_id
  tags            = var.tag_definitions
}
