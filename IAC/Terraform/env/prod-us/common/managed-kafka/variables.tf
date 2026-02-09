variable "host_project_id" {
  description = "The GCP Host Project ID"
  type        = string
}

variable "svc_project_id" {
  description = "The GCP Service Project ID in which to create Managed Kafka Cluster."
  type        = string
}

variable "region" {
  description = "The GCP Region in which to create the Kafka cluster."
  type        = string
  nullable    = false
  default     = "us-east4"
}

variable "cluster_id" {
  description = "The Name of the Managed Kafka Cluster"
  type        = string
  nullable    = false
}

variable "kafka_subnet_name" {
  description = "The Subnet Name where the Managed Kafka Cluster is provisioned."
  type        = string
  nullable    = false
}

variable "vcpu_count" {
  description = "The vCPU count for the provisioned kafka cluster."
  type        = number
  nullable    = false
}

variable "memory_size_gib" {
  description = "The memory size (in GiB) for the provisioned kafka cluster."
  type        = number
  nullable    = false
}

variable "rebalance_config" {
  description = "The rebalance behavior for the cluster."
  type        = string
  nullable    = false
  default     = "AUTO_REBALANCE_ON_SCALE_UP"
}

variable "kafka_topics" {
  description = "Kafka topics configuration."
  type = map(object({
    topic_id           = string
    partition_count    = number
    replication_factor = number
    configs            = optional(map(string), {})
  }))
  default = null
}
