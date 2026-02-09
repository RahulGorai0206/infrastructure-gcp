compute_instance = {
  prod-eu-mgmt-vm-eu-west3-01 = {
    machine_name         = "prod-eu-mgmt-vm-eu-west3-01"
    project_id           = "rahul-production-eu"
    machine_type         = "e2-medium"
    region               = "europe-west3"
    enable_external_ip   = false
    generate_internal_ip = false
    internal_ip_address  = ["10.3.0.5"]
    network              = "projects/rahul-management/global/networks/prod-eu-main-vpc"
    subnetwork           = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-mgmt-pvt-eu-west3-subnet"
    network_tags         = ["allow-iap-access"]
    instance_count       = 1
    vm_description       = "Management VM"
    machine_zone         = ["europe-west3-a"]
    vm_deletion_protect  = true
    metadata = {
      "vmDnsSetting" = "ZonalOnly"
    }
    instance_image_selflink = "projects/ubuntu-os-cloud/global/images/ubuntu-2404-noble-amd64-v20250819"
    service_account = {
      email  = "prod-eu-mgmt-sa@rahul-production-eu.iam.gserviceaccount.com"
      scopes = ["cloud-platform"]
    }
    instance_labels = {
      "purpose" = "management-vm",
      "env"     = "prod-eu"
    }
    boot_disk0_info = {
      disk_size_gb = 30
      disk_type    = "pd-standard"
    }
  }

  prod-eu-postgress-vm-eu-west3-01 = {
    machine_name         = "prod-eu-postgress-vm-eu-west3-01"
    project_id           = "rahul-production-eu"
    machine_type         = "e2-medium"
    region               = "europe-west3"
    enable_external_ip   = false
    generate_internal_ip = false
    internal_ip_address  = ["10.3.48.5"]
    network              = "projects/rahul-management/global/networks/prod-eu-main-vpc"
    subnetwork           = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-postgres-pvt-eu-west3-subnet"
    network_tags         = ["allow-iap-access"]
    instance_count       = 1
    vm_description       = "VM to manage postgreSQL Database Servers"
    machine_zone         = ["europe-west3-a"]
    vm_deletion_protect  = true
    metadata = {
      "vmDnsSetting" = "ZonalOnly"
    }
    instance_image_selflink = "projects/ubuntu-os-cloud/global/images/ubuntu-2404-noble-amd64-v20250819"
    service_account = {
      email  = "prod-eu-postgre-sa@rahul-production-eu.iam.gserviceaccount.com"
      scopes = ["cloud-platform"]
    }
    instance_labels = {
      "purpose" = "postgresql",
      "env"     = "prod-eu"
    }
    boot_disk0_info = {
      disk_size_gb = 75
      disk_type    = "pd-balanced"
    }
  }
}
