resource "google_dataflow_flex_template_job" "dataflow" {
  name                         = var.name
  container_spec_gcs_path      = var.container_spec_gcs_path
  parameters                   = var.parameters
  labels                       = var.labels
  transform_name_mapping       = var.transform_name_mapping
  max_workers                  = var.max_workers
  num_workers                  = var.num_workers
  on_delete                    = var.on_delete
  skip_wait_on_job_termination = var.skip_wait_on_job_termination
  project                      = var.project
  region                       = var.region
  service_account_email        = var.service_account_email
  network                      = var.network
  subnetwork                   = var.subnetwork
  machine_type                 = var.machine_type
  ip_configuration             = var.ip_configuration
  additional_experiments       = var.additional_experiments
  enable_streaming_engine      = var.enable_streaming_engine
}

