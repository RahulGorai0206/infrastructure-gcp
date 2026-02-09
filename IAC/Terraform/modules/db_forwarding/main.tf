# Data source to reference existing project managed by rahul-org
data "google_project" "db_forwarding" {
  project_id = var.project_id
}

# Create service account for db forwarding
resource "google_service_account" "db_forwarding_sa" {
  account_id   = "db-forwarding-sa"
  display_name = "Database Forwarding Service Account"
  project      = data.google_project.db_forwarding.project_id
}

# Grant Cloud SQL permissions to the service account
resource "google_project_iam_member" "db_forwarding_sa_cloudsql_client" {
  project = data.google_project.db_forwarding.project_id
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${google_service_account.db_forwarding_sa.email}"
}

resource "google_project_iam_member" "db_forwarding_sa_cloudsql_viewer" {
  project = data.google_project.db_forwarding.project_id
  role    = "roles/cloudsql.viewer"
  member  = "serviceAccount:${google_service_account.db_forwarding_sa.email}"
}

resource "google_project_iam_member" "db_forwarding_sa_cloudsql_instance_user" {
  project = data.google_project.db_forwarding.project_id
  role    = "roles/cloudsql.instanceUser"
  member  = "serviceAccount:${google_service_account.db_forwarding_sa.email}"
}

# Create dedicated firewall rule for db_forwarding VM
resource "google_compute_firewall" "db_forwarding_iap_ssh" {
  name        = "${data.google_project.db_forwarding.project_id}-iap-ssh-allow"
  network     = var.network
  project     = var.host_project_id # Firewall rules must be in the network's project
  direction   = "INGRESS"
  priority    = 1000
  description = "Allow SSH access to db_forwarding VM via IAP only"

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["35.235.240.0/20"] # Google IAP IP range only
  target_tags   = ["db-forwarding-iap"]
}

# Create firewall rule for internal database connections (RESTRICTED)
resource "google_compute_firewall" "db_forwarding_internal_db" {
  name        = "${data.google_project.db_forwarding.project_id}-internal-db-allow"
  network     = var.network
  project     = "rahul-management" # Firewall rules must be in the network's project
  direction   = "INGRESS"
  priority    = 1000
  description = "Allow management VMs to connect to database forwarding VM for database access"

  allow {
    protocol = "tcp"
    ports    = var.database_ports # Configurable database ports
  }

  # DYNAMIC: Use the database forwarding VM's IP as source
  source_ranges = concat(
    var.allowed_source_ips,
    [google_compute_instance.db_forwarding_vm.network_interface[0].network_ip]
  )
  target_tags = ["db-forwarding-internal"]
}


# Create boot disk for the VM
resource "google_compute_disk" "db_forwarding_boot_disk" {
  name    = "${var.vm_name}-boot-disk"
  type    = var.disk_type
  zone    = var.zone
  size    = var.disk_size
  project = data.google_project.db_forwarding.project_id

  labels = var.disk_labels

  image = var.disk_image
}

# Create the VM instance
resource "google_compute_instance" "db_forwarding_vm" {
  name         = var.vm_name
  machine_type = var.machine_type
  zone         = var.zone
  project      = data.google_project.db_forwarding.project_id

  description = var.vm_description

  # Boot disk configuration
  boot_disk {
    source      = google_compute_disk.db_forwarding_boot_disk.id
    auto_delete = var.disk_auto_delete
  }

  # Network interface
  network_interface {
    network    = var.network
    subnetwork = var.subnetwork
    network_ip = var.network_ip
    stack_type = var.stack_type
  }

  # Service account
  service_account {
    email  = google_service_account.db_forwarding_sa.email
    scopes = var.service_account_scopes
  }

  # Metadata
  metadata = var.metadata

  # Labels
  labels = var.vm_labels

  # Tags for firewall rules
  tags = ["db-forwarding-iap", "db-forwarding-internal"]

  # Scheduling
  scheduling {
    automatic_restart   = var.automatic_restart
    on_host_maintenance = var.on_host_maintenance
    preemptible         = var.preemptible
    provisioning_model  = var.provisioning_model
  }

  # Shielded VM configuration
  shielded_instance_config {
    enable_integrity_monitoring = var.enable_integrity_monitoring
    enable_secure_boot          = var.enable_secure_boot
    enable_vtpm                 = var.enable_vtpm
  }

  # Deletion protection
  deletion_protection = var.deletion_protection

  # Lifecycle
  lifecycle {
    ignore_changes = [
      metadata["ssh-keys"],
      shielded_instance_config,
    ]
  }
}
