module "cloud_run_v2" {
  source                           = "../../../../modules/cloud-run"
  for_each                         = var.cloud_run
  project_id                       = var.service_project_id
  service_name                     = each.value.service_name
  location                         = each.value.location
  create_service_account           = each.value.create_service_account
  service_account                  = each.value.service_account
  service_labels                   = each.value.service_labels
  cloud_run_deletion_protection    = each.value.cloud_run_deletion_protection
  ingress                          = each.value.ingress
  vpc_access                       = each.value.vpc_access
  volumes                          = each.value.volumes
  containers                       = each.value.containers
  max_instance_request_concurrency = each.value.max_instance_request_concurrency
  template_scaling                 = each.value.scaling
  service_scaling                  = each.value.service_scaling
  launch_stage                     = each.value.launch_stage
  template_annotations             = each.value.template_annotations
  datadog_service_name             = each.value.datadog_service_name
  depends_on                       = [module.service_accounts, google_pubsub_topic_iam_member.member, google_pubsub_subscription_iam_member.subscription_member, google_secret_manager_secret_iam_member.secret_bindings]
}
