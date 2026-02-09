/******************************************
  Module for Terraform Deployment
 *****************************************/

data "google_service_account" "terraform" {
  account_id = var.service_account_terraform["service_account"]
}

module "member_roles_terraform" {
  source                  = "../../../modules/iam/member-iam"
  service_account_address = data.google_service_account.terraform.email
  project                 = var.project_id
  project_roles           = ["roles/compute.admin", "roles/storage.admin", "roles/vpcaccess.admin", "roles/iam.serviceAccountAdmin", "roles/serviceusage.serviceUsageAdmin", "roles/dns.admin", ]
}

/******************************************
  Module for Audit SA
 *****************************************/

module "member_roles_audit" {
  source                  = "../../../modules/iam/member-iam"
  service_account_address = "auditor-pr-04788-sa@gcp-auditor.iam.gserviceaccount.com" // Just for auditing purpose for Searce's side. It will be removed after handover
  project                 = var.project_id
  project_roles           = ["roles/cloudsql.viewer", "roles/storage.objectViewer", "roles/compute.viewer", "roles/iam.securityReviewer", "roles/cloudfunctions.viewer", "roles/run.viewer"]
}

/******************************************
  Module for Kubernetes Service agents of Dev Project
 *****************************************/

module "member_roles_kubernetes_agent" {
  source                  = "../../../modules/iam/member-iam"
  service_account_address = "service-828407182283@container-engine-robot.iam.gserviceaccount.com" // Just for auditing purpose for Searce's side. It will be removed after handover
  project                 = var.project_id
  project_roles           = ["roles/container.hostServiceAgentUser"]
}

/******************************************
  Module for Dataproc Control Plane Identity of Dev Project
 *****************************************/

module "member_roles_dataproc_control_plane" {
  source                  = "../../../modules/iam/member-iam"
  service_account_address = "service-828407182283@dataproc-accounts.iam.gserviceaccount.com"
  project                 = var.project_id
  project_roles           = ["roles/compute.networkViewer"]
}