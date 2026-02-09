# Get project information
data "google_project" "rahul_production_eu" {
  project_id = "rahul-production-eu"
}

module "db_forwarding" {
  source = "../../../../modules/db_forwarding"

  project_id = data.google_project.rahul_production_eu.project_id

  # VM Configuration for EU production
  vm_description = "Database Forwarding VM - EU Production"
  machine_type   = "e2-standard-2"
  zone           = "europe-west3-a"

  # Disk Configuration
  disk_type        = "pd-standard"
  disk_size        = 10
  disk_auto_delete = false

  # Network Configuration (using EU production network)
  network         = "projects/rahul-management/global/networks/prod-eu-main-vpc"
  host_project_id = "rahul-management"
  subnetwork      = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-mgmt-pvt-eu-west3-subnet"
  network_ip      = "10.3.0.10" # Requested IP address for EU

  # VM Labels for EU production
  vm_labels = {
    env                        = "prod-eu"
    purpose                    = "db-forwarding"
    goog-terraform-provisioned = "true"
  }

  # Firewall Configuration - Additional allowed source IPs (if any)
  allowed_source_ips = []

  # Database ports (only what you actually use)
  database_ports = ["3306", "5432"]
}