variable "name" {
  description = "A unique name for the Dataflow job."
  type        = string
}

variable "container_spec_gcs_path" {
  description = "The GCS path to the Dataflow job template."
  type        = string
}

variable "parameters" {
  description = "Template specific Key/Value pairs."
  type        = map(string)
  default     = {}
}

variable "labels" {
  description = "User labels for the job."
  type        = map(string)
  default     = {}
}

variable "transform_name_mapping" {
  description = "Map of transform name prefixes to be replaced when updating a pipeline."
  type        = map(string)
  default     = {}
}

variable "max_workers" {
  description = "The maximum number of workers permitted to work on the job."
  type        = number
  default     = null
}

variable "num_workers" {
  description = "The number of workers permitted to work on the job."
  type        = number
  default     = null
}

variable "on_delete" {
  description = "Specifies behavior of deletion during terraform destroy. One of 'drain' or 'cancel'."
  type        = string
  default     = "cancel"
  validation {
    condition     = contains(["drain", "cancel"], var.on_delete)
    error_message = "The on_delete value must be either 'drain' or 'cancel'."
  }
}

variable "skip_wait_on_job_termination" {
  description = "If set to true, Terraform will not wait for the job to terminate upon deletion."
  type        = bool
  default     = false
}

variable "project" {
  description = "The project in which the resource belongs."
  type        = string
  default     = null
}

variable "region" {
  description = "The region in which the created job should run."
  type        = string
  default     = null
}

variable "service_account_email" {
  description = "The Service Account email used to create the job."
  type        = string
  default     = null
}

variable "network" {
  description = "The network to which VMs will be assigned."
  type        = string
  default     = null
}

variable "subnetwork" {
  description = "The subnetwork to which VMs will be assigned."
  type        = string
  default     = null
}

variable "machine_type" {
  description = "The machine type to use for the job."
  type        = string
  default     = null
}

variable "ip_configuration" {
  description = "The configuration for VM IPs. Options are 'WORKER_IP_PUBLIC' or 'WORKER_IP_PRIVATE'."
  type        = string
  default     = null
  validation {
    condition     = var.ip_configuration == null ? true : contains(["WORKER_IP_PUBLIC", "WORKER_IP_PRIVATE"], var.ip_configuration)
    error_message = "The ip_configuration value must be either 'WORKER_IP_PUBLIC' or 'WORKER_IP_PRIVATE'."
  }
}

variable "additional_experiments" {
  description = "List of experiments that should be used by the job."
  type        = list(string)
  default     = []
}

variable "enable_streaming_engine" {
  description = "Enable/disable the use of Streaming Engine for the job."
  type        = bool
  default     = false
}