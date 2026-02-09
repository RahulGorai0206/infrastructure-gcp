# Get project information
data "google_project" "rahul_production_us" {
  project_id = "rahul-production-us"
}

module "db_forwarding" {
  source = "../../../../modules/db_forwarding"

  project_id = data.google_project.rahul_production_us.project_id

  # VM Configuration for US production
  vm_description = "Database Forwarding VM - US Production"
  machine_type   = "e2-standard-2"
  zone           = "us-east4-a"

  # Disk Configuration
  disk_type        = "pd-standard"
  disk_size        = 10
  disk_auto_delete = false

  # Network Configuration (using US production network)
  network         = "projects/rahul-management/global/networks/prod-us-main-vpc"
  host_project_id = "rahul-management"
  subnetwork      = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-mgmt-pvt-us-east4-subnet"
  network_ip      = "10.2.0.10" # Requested IP address for US

  # VM Labels for US production
  vm_labels = {
    env                        = "prod-us"
    purpose                    = "db-forwarding"
    goog-terraform-provisioned = "true"
  }

  # Firewall Configuration - Additional allowed source IPs (if any)
  allowed_source_ips = []

  # Database ports (only what you actually use)
  database_ports = ["3306", "5432"]
}
