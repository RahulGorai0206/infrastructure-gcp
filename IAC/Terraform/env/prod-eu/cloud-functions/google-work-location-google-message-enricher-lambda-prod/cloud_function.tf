module "cloud_run_v2_service" {
  for_each = {
    for service in var.cloud_run_services : service.service_name => service
  }

  source = "../../../../modules/cloud-run-function"

  project_id                       = var.service_project_id
  name                             = each.value.service_name
  location                         = each.value.location
  description                      = each.value.description
  service_labels                   = each.value.service_labels
  service_annotations              = lookup(each.value, "service_annotations", {})
  ingress                          = each.value.ingress
  launch_stage                     = lookup(each.value, "launch_stage", null)
  custom_audiences                 = lookup(each.value, "custom_audiences", [])
  deletion_protection              = lookup(each.value, "deletion_protection", lookup(each.value, "cloud_run_deletion_protection", false))
  revision                         = lookup(each.value, "revision", null)
  template_labels                  = lookup(each.value, "template_labels", {})
  template_annotations             = lookup(each.value, "template_annotations", {})
  timeout                          = lookup(each.value, "timeout", null)
  create_service_account           = each.value.create_service_account
  service_account                  = each.value.service_account
  service_account_project_roles    = lookup(each.value, "service_account_project_roles", [])
  execution_environment            = each.value.execution_environment
  encryption_key                   = lookup(each.value, "encryption_key", null)
  max_instance_request_concurrency = lookup(each.value, "max_instance_request_concurrency", null)
  session_affinity                 = lookup(each.value, "session_affinity", false)
  service_scaling                  = each.value.service_scaling
  template_scaling                 = each.value.template_scaling
  vpc_access                       = each.value.vpc_access
  build_config                     = each.value.build_config
  container = {
    name            = each.value.container.container_name
    image           = each.value.container.container_image
    command         = lookup(each.value.container, "container_command", null)
    args            = lookup(each.value.container, "container_args", null)
    working_dir     = lookup(each.value.container, "working_dir", null)
    ports           = lookup(each.value.container, "ports", [])
    resources       = lookup(each.value.container, "resources", null)
    startup_probe   = length(lookup(each.value.container, "startup_probe", [])) > 0 ? each.value.container.startup_probe[0] : null
    liveness_probe  = length(lookup(each.value.container, "liveness_probe", [])) > 0 ? each.value.container.liveness_probe[0] : null
    env_vars        = lookup(each.value.container, "env_vars", {})
    env_secret_vars = lookup(each.value.container, "env_secret_vars", {})
    volume_mounts   = lookup(each.value.container, "volume_mounts", [])
  }

  depends_on = [null_resource.function_build]
}

moved {
  from = google_cloud_run_v2_service.main["google-work-location-google-msg-enricher-prod"]
  to   = module.cloud_run_v2_service["google-work-location-google-msg-enricher-prod"].google_cloud_run_v2_service.main
}

locals {
  service_function_targets = {
    for service in var.cloud_run_services : service.service_name => service.build_config.function_target
    if service.build_config != null
  }

  build_config_content = templatefile("${path.module}/build_config.yaml.tpl", {
    google_function_target_value    = var.cloud_run_services[0].build_config.function_target
    google_function_source          = var.cloud_run_services[0].build_config.source_location
    google_function_container_image = var.cloud_run_services[0].container.container_image
    node_version                    = var.cloud_run_services[0].node_version
    project_id                      = var.service_project_id
  })
}

resource "local_file" "build_config" {
  filename = "build_config.yaml"
  content  = local.build_config_content
}

resource "null_resource" "function_build" {
  provisioner "local-exec" {
    command = "gcloud builds submit --config=build_config.yaml --no-source --region=${var.cloud_run_services[0].location} --project=${var.service_project_id}"
  }
  depends_on = [local_file.build_config]
}
