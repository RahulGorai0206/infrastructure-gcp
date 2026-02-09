variable "project_id" {
  description = "GCP Project ID for db_forwarding"
  type        = string
}


# VM Configuration
variable "vm_name" {
  description = "Name of the VM instance"
  type        = string
  default     = "db-forwarding-vm"
}

variable "vm_description" {
  description = "Description of the VM instance"
  type        = string
  default     = "Database Forwarding VM"
}

variable "machine_type" {
  description = "Machine type for the VM"
  type        = string
  default     = "e2-standard-2"
}

variable "zone" {
  description = "Zone for the VM"
  type        = string
  default     = "us-east4-a"
}

# Disk Configuration
variable "disk_type" {
  description = "Type of the boot disk"
  type        = string
  default     = "pd-standard"
}

variable "disk_size" {
  description = "Size of the boot disk in GB"
  type        = number
  default     = 100
}

variable "disk_image" {
  description = "Image for the boot disk"
  type        = string
  default     = "https://www.googleapis.com/compute/v1/projects/ubuntu-os-cloud/global/images/ubuntu-2404-noble-amd64-v20250527"
}

variable "disk_auto_delete" {
  description = "Whether the disk should be auto-deleted when the instance is deleted"
  type        = bool
  default     = false
}

variable "disk_labels" {
  description = "Labels for the boot disk"
  type        = map(string)
  default = {
    "goog-terraform-provisioned" = "true"
    "type"                       = "boot"
  }
}

# Network Configuration
variable "network" {
  description = "Network for the VM"
  type        = string
  default     = "projects/rahul-management/global/networks/dev-main-vpc"
}

variable "host_project_id" {
  description = "Network for the VM"
  type        = string
  default     = "rahul-management"
}

variable "subnetwork" {
  description = "Subnetwork for the VM"
  type        = string
  default     = "projects/rahul-management/regions/us-east4/subnetworks/dev-mgmt-pvt-us-east4-subnet"
}

variable "network_ip" {
  description = "Internal IP address for the VM"
  type        = string
  default     = "10.1.0.6"
}

variable "stack_type" {
  description = "Stack type for the network interface"
  type        = string
  default     = "IPV4_ONLY"
}

# Service Account Configuration
variable "service_account_scopes" {
  description = "Scopes for the service account"
  type        = list(string)
  default     = ["https://www.googleapis.com/auth/cloud-platform"]
}

# VM Configuration
variable "metadata" {
  description = "Metadata for the VM"
  type        = map(string)
  default = {
    vmDnsSetting = "ZonalOnly"
  }
}

variable "vm_labels" {
  description = "Labels for the VM"
  type        = map(string)
  default = {
    env                        = "dev"
    purpose                    = "db-forwarding"
    goog-terraform-provisioned = "true"
  }
}

# Removed vm_tags variable since we hardcode the IAP tag

# Scheduling Configuration
variable "automatic_restart" {
  description = "Whether the VM should automatically restart"
  type        = bool
  default     = true
}

variable "on_host_maintenance" {
  description = "Behavior during host maintenance"
  type        = string
  default     = "MIGRATE"
}

variable "preemptible" {
  description = "Whether the VM is preemptible"
  type        = bool
  default     = false
}

variable "provisioning_model" {
  description = "Provisioning model for the VM"
  type        = string
  default     = "STANDARD"
}

# Security Configuration
variable "enable_integrity_monitoring" {
  description = "Enable integrity monitoring"
  type        = bool
  default     = true
}

variable "enable_secure_boot" {
  description = "Enable secure boot"
  type        = bool
  default     = true
}

variable "enable_vtpm" {
  description = "Enable vTPM"
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = false
}

# Firewall Configuration
variable "allowed_source_ips" {
  description = "List of specific source IP addresses allowed to connect to the database forwarding VM"
  type        = list(string)
  default     = []
}

variable "database_ports" {
  description = "List of database ports to allow"
  type        = list(string)
  default     = ["3306", "5432"] # MySQL and PostgreSQL by default
}
