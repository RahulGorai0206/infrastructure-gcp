variable "project_id" {
  description = "Project ID in which to create GCP Managed Kafka Cluster."
  type        = string
  nullable    = false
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

variable "subnet_id" {
  description = "The Subnet ID where the Kafka Cluster to be provisioned."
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
  type = map(object({
    topic_id           = string
    partition_count    = number
    replication_factor = number
    configs            = optional(map(string), {})
  }))
  default = null
}

variable "configure_kafka_connectors" {
  type        = bool
  description = "Enables the Configuration of Kafka Connectors for GCP Sources like Pub/Sub Topics."
  default     = false
}