project_id = "rahul-cloud"
region     = "us-west1"
vpc_config = {
  "vpc1" = {
    project_id              = "rahul-cloud"
    network_name            = "rahul-stage-main-01-vpc"
    shared_vpc_host         = false
    auto_create_subnetworks = false
  },
  "vpc2" = {
    project_id              = "rahul-cloud"
    network_name            = "rahul-stage-main-02-vpc"
    shared_vpc_host         = false
    auto_create_subnetworks = false
  }
}

subnets = [
  {
    subnet_name           = "rahul-stage-mgmt-pvt-us-wst1-subnet"
    subnet_ip             = "10.10.131.0/24"
    subnet_region         = "us-west1"
    subnet_private_access = "true"
    subnet_flow_logs      = "false"
  },
  {
    subnet_name           = "rahul-stage-gke-pvt-us-wst1-subnet"
    subnet_ip             = "10.10.141.0/24"
    subnet_region         = "us-west1"
    subnet_private_access = "true"
    subnet_flow_logs      = "false"
  },
  {
    subnet_name           = "rahul-stage-gke-standard-pvt-us-ct1-subnet"
    subnet_ip             = "172.16.0.0/20"
    subnet_region         = "us-central1"
    subnet_private_access = "true"
    subnet_flow_logs      = "false"
  }
]
secondary_ranges = {
  rahul-stage-gke-pvt-us-wst1-subnet = [
    {
      range_name    = "rahul-stage-gke-pod-range"
      ip_cidr_range = "172.16.16.0/20"
    },
    {
      range_name    = "rahul-stage-gke-svc-range"
      ip_cidr_range = "172.16.32.0/20"
    }
  ],
  rahul-stage-gke-standard-pvt-us-ct1-subnet = [
    {
      range_name    = "rahul-stage-gke-standard-pod-range"
      ip_cidr_range = "10.10.138.0/24"
    },
    {
      range_name    = "rahul-stage-gke-standard-svc-range"
      ip_cidr_range = "10.10.154.0/24"
    }
  ],
}
