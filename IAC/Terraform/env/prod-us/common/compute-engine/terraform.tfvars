compute_instance = {
  prod-us-mgmt-vm-us-east4-01 = {
    machine_name         = "prod-us-mgmt-vm-us-east4-01"
    project_id           = "rahul-production-us"
    machine_type         = "e2-medium"
    region               = "us-east4"
    enable_external_ip   = false
    generate_internal_ip = false
    internal_ip_address  = ["10.2.0.5"]
    network              = "projects/rahul-management/global/networks/prod-us-main-vpc"
    subnetwork           = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-mgmt-pvt-us-east4-subnet"
    network_tags         = ["allow-iap-access"]
    instance_count       = 1
    vm_description       = "Management VM"
    machine_zone         = ["us-east4-a"]
    vm_deletion_protect  = true
    metadata = {
      "vmDnsSetting" = "ZonalOnly"
    }
    instance_image_selflink = "projects/ubuntu-os-cloud/global/images/ubuntu-2404-noble-amd64-v20250527"
    service_account = {
      email  = "prod-us-mgmt-sa@rahul-production-us.iam.gserviceaccount.com"
      scopes = ["cloud-platform"]
    }
    instance_labels = {
      "purpose" = "management-vm",
      "env"     = "prod-us"
    }
    boot_disk0_info = {
      disk_size_gb = 30
      disk_type    = "pd-standard"
    }
  }
  prod-us-postgress-vm-us-east4-01 = {
    machine_name         = "prod-us-postgress-vm-us-east4-01"
    project_id           = "rahul-production-us"
    machine_type         = "e2-medium"
    region               = "us-east4"
    enable_external_ip   = false
    generate_internal_ip = false
    internal_ip_address  = ["10.2.48.5"]
    network              = "projects/rahul-management/global/networks/prod-us-main-vpc"
    subnetwork           = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-postgres-pvt-us-east4-subnet"
    network_tags         = ["allow-iap-access"]
    instance_count       = 1
    vm_description       = "VM to manage postgreSQL Database Servers"
    machine_zone         = ["us-east4-a"]
    vm_deletion_protect  = true
    metadata = {
      "vmDnsSetting" = "ZonalOnly"
    }
    instance_image_selflink = "projects/ubuntu-os-cloud/global/images/ubuntu-2404-noble-amd64-v20250527"
    service_account = {
      email  = "prod-us-postgre-sa@rahul-production-us.iam.gserviceaccount.com"
      scopes = ["cloud-platform"]
    }
    instance_labels = {
      "purpose" = "postgresql",
      "env"     = "prod-us"
    }
    boot_disk0_info = {
      disk_size_gb = 75
      disk_type    = "pd-balanced"
    }
  }
}
