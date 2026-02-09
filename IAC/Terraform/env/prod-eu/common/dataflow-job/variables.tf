variable "dataflow_jobs" {
  description = "A map of Dataflow jobs to create. The key is a logical name for the job."
  type = map(object({
    name                         = string
    container_spec_gcs_path      = string
    staging_location             = string
    parameters                   = optional(map(string), {})
    labels                       = optional(map(string), {})
    transform_name_mapping       = optional(map(string), {})
    max_workers                  = optional(number)
    num_workers                  = optional(number)
    on_delete                    = optional(string, "cancel")
    skip_wait_on_job_termination = optional(bool, false)
    project                      = optional(string)
    region                       = optional(string)
    service_account_email        = optional(string)
    network                      = optional(string)
    subnetwork                   = optional(string)
    machine_type                 = optional(string)
    ip_configuration             = optional(string)
    additional_experiments       = optional(list(string), [])
    enable_streaming_engine      = optional(bool, false)
  }))
  default = {}
}