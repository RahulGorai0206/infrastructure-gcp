module "service_account" {
  source               = "../../../../modules/iam/service-account-new"
  project_id           = "rbn-development"
  service_account_name = "op-scim"
}

resource "google_secret_manager_secret_iam_member" "secret_binding" {
  project   = "rbn-development"
  secret_id = "1password_scimsession"
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${module.service_account.email}"
}
