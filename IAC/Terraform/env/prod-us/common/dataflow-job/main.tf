module "dataflow_flex_template_job" {
  source   = "../../../../modules/dataflow-job"
  for_each = var.dataflow_jobs

  name                         = each.value.name
  container_spec_gcs_path      = each.value.container_spec_gcs_path
  parameters                   = each.value.parameters
  labels                       = each.value.labels
  transform_name_mapping       = each.value.transform_name_mapping
  max_workers                  = each.value.max_workers
  num_workers                  = each.value.num_workers
  on_delete                    = each.value.on_delete
  skip_wait_on_job_termination = each.value.skip_wait_on_job_termination
  project                      = each.value.project
  region                       = each.value.region
  service_account_email        = each.value.service_account_email
  network                      = each.value.network
  subnetwork                   = each.value.subnetwork
  machine_type                 = each.value.machine_type
  ip_configuration             = each.value.ip_configuration
  additional_experiments       = each.value.additional_experiments
  enable_streaming_engine      = each.value.enable_streaming_engine
}
