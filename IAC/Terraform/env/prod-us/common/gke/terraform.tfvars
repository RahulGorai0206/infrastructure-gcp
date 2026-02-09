project_id          = "rahul-production-us"
region              = "us-east4"
is_regional         = true
network             = "prod-us-main-vpc"
network_project_id  = "rahul-management"
subnetwork          = "prod-us-gke-pvt-us-east4-subnet"
deletion_protection = true


# cluster configurations
cluster_name                         = "prod-us-east4-cluster-gke"
master_ipv4_cidr_block               = "10.2.112.0/28"
enable_private_endpoint              = true
enable_private_nodes                 = true
enable_binary_authorization          = false
remove_default_node_pool             = true
gateway_api_channel                  = "CHANNEL_STANDARD"
ip_range_pods                        = "prod-us-gke-pod-range"
ip_range_services                    = "prod-us-gke-svc-range"
identity_namespace                   = "enabled"
enable_cost_allocation               = true
security_posture_mode                = "BASIC"
security_posture_vulnerability_mode  = "VULNERABILITY_BASIC"
enable_secret_manager_addon          = true
release_channel                      = "REGULAR"
maintenance_start_time               = "2021-08-01T05:00:00Z"
maintenance_end_time                 = "2031-08-01T09:00:00Z"
maintenance_recurrence               = "FREQ=DAILY"
service_account                      = "prod-us-gke-sa@rahul-production-us.iam.gserviceaccount.com"
disable_legacy_metadata_endpoints    = true
logging_service                      = "none"
monitoring_enable_managed_prometheus = true
monitoring_enabled_components        = ["SYSTEM_COMPONENTS", "APISERVER", "SCHEDULER", "CONTROLLER_MANAGER", "POD", "HPA", "KUBELET", "CADVISOR", "STATEFULSET"]
cluster_autoscaling = {
  enabled            = false
  enable_secure_boot = true
}


# /******************************************
#    Nodepool Configuration & Details
# *****************************************/

node_pools = [
  {
    name               = "debezium-node-pool"
    auto_repair        = true
    auto_upgrade       = true
    disk_size_gb       = 100
    disk_type          = "pd-balanced"
    local_ssd_count    = 0
    machine_type       = "e2-standard-4"
    min_count          = 1
    max_count          = 10
    max_pods_per_node  = 110
    max_surge          = 1
    max_unavailable    = 1
    node_count         = 1
    initial_node_count = 1
    preemptible        = false
    service_account    = "prod-us-gke-sa@rahul-production-us.iam.gserviceaccount.com"
  }
]

node_pools_labels = { // refer this https://github.com/terraform-google-modules/terraform-google-kubernetes-engine/blob/22712d49ce105c9a18b48cd0a79bb4c15d07844c/examples/node_pool/main.tf#L120
  debezium-node-pool = {
    purpose     = "debezium-cluster",
    environment = "prod-us"
  }
}
