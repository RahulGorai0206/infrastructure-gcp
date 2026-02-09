# Get project information
data "google_project" "rbn_development" {
  project_id = "rbn-development"
}

module "db_forwarding" {
  source = "../../../../modules/db_forwarding"


  project_id = data.google_project.rbn_development.project_id

  # VM Configuration for staging
  vm_description = "Database Forwarding VM - Development"
  machine_type   = "e2-standard-2"
  zone           = "us-east4-a"

  # Disk Configuration
  disk_type        = "pd-standard"
  disk_size        = 10
  disk_auto_delete = false

  # Network Configuration (using development network for staging)
  network         = "projects/rahul-management/global/networks/dev-main-vpc"
  host_project_id = "rahul-management"
  subnetwork      = "projects/rahul-management/regions/us-east4/subnetworks/dev-mgmt-pvt-us-east4-subnet"
  network_ip      = "10.1.1.6" # Requested IP address

  # VM Labels for staging
  vm_labels = {
    env                        = "development"
    purpose                    = "db-forwarding"
    goog-terraform-provisioned = "true"
  }

  # Firewall Configuration - Additional allowed source IPs (if any)
  allowed_source_ips = []

  # Database ports (only what you actually use)
  database_ports = ["3306", "5432"]
}