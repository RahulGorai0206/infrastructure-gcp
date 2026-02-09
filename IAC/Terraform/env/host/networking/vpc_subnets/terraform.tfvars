# Host & Service Project IDs
host_project_id     = "rahul-management"
service_project_ids = ["rbn-development", "rahul-production-us", "rahul-production-eu"]

# Service Project Networking
# These VPCs will be created in the host_project_id.
svc_project_networking = {
  # /******************************************
  #           Dev Environment VPC
  # *****************************************/ 
  dev-main-vpc = {
    network_name = "dev-main-vpc"
    routing_mode = "GLOBAL"
    subnets = [
      {
        subnet_name           = "dev-mgmt-pvt-us-east4-subnet"
        subnet_cidr           = "10.1.0.0/20"
        subnet_region         = "us-east4"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "dev-vpc-access-pvt-us-east4-subnet"
        subnet_cidr           = "10.1.16.0/20"
        subnet_region         = "us-east4"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "dev-kafka-pvt-us-east4-subnet"
        subnet_cidr           = "10.1.32.0/20"
        subnet_region         = "us-east4"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "dev-proxy-us-east4-subnet"
        subnet_cidr           = "10.1.128.0/22"
        subnet_region         = "us-east4"
        purpose               = "REGIONAL_MANAGED_PROXY"
        subnet_private_access = "false"
        subnet_flow_logs      = "false"
        role                  = "ACTIVE"
      },
      {
        subnet_name           = "dev-postgres-pvt-us-east4-subnet"
        subnet_cidr           = "10.1.48.0/20"
        subnet_region         = "us-east4"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "dev-gke-pvt-us-east4-subnet"
        subnet_cidr           = "10.1.64.0/20"
        subnet_region         = "us-east4"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "dev-gke-auto-pvt-us-east4-subnet"
        subnet_cidr           = "10.1.144.0/20"
        subnet_region         = "us-east4"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      }
    ]
    secondary_ranges = {
      dev-gke-pvt-us-east4-subnet = [
        {
          range_name    = "dev-gke-pod-range"
          ip_cidr_range = "10.1.80.0/20"
        },
        {
          range_name    = "dev-gke-svc-range"
          ip_cidr_range = "10.1.96.0/20"
        }
      ],
      dev-gke-auto-pvt-us-east4-subnet = [
        {
          range_name    = "dev-gke-auto-pod-range"
          ip_cidr_range = "10.1.160.0/20"
        },
        {
          range_name    = "dev-gke-auto-svc-range"
          ip_cidr_range = "10.1.176.0/20"
        }
      ]
    }
  },
  # /******************************************
  #           Prod US Environment VPC
  # *****************************************/
  prod-us-main-vpc = {
    network_name = "prod-us-main-vpc"
    routing_mode = "GLOBAL"
    subnets = [
      {
        subnet_name           = "prod-us-mgmt-pvt-us-east4-subnet"
        subnet_cidr           = "10.2.0.0/20"
        subnet_region         = "us-east4"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "prod-us-vpc-access-pvt-us-east4-subnet"
        subnet_cidr           = "10.2.16.0/20"
        subnet_region         = "us-east4"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "prod-us-kafka-pvt-us-east4-subnet"
        subnet_cidr           = "10.2.32.0/20"
        subnet_region         = "us-east4"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "prod-us-postgres-pvt-us-east4-subnet"
        subnet_cidr           = "10.2.48.0/20"
        subnet_region         = "us-east4"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "prod-us-gke-pvt-us-east4-subnet"
        subnet_cidr           = "10.2.64.0/20"
        subnet_region         = "us-east4"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "prod-us-proxy-us-east4-subnet"
        subnet_cidr           = "10.2.128.0/22"
        subnet_region         = "us-east4"
        purpose               = "REGIONAL_MANAGED_PROXY"
        subnet_private_access = "false"
        subnet_flow_logs      = "false"
        role                  = "ACTIVE"
      },
    ]
    secondary_ranges = {
      prod-us-gke-pvt-us-east4-subnet = [
        {
          range_name    = "prod-us-gke-pod-range"
          ip_cidr_range = "10.2.80.0/20"
        },
        {
          range_name    = "prod-us-gke-svc-range"
          ip_cidr_range = "10.2.96.0/20"
        }
      ]
    }
  },

  # /******************************************
  #           Prod EU Environment VPC
  # *****************************************/
  prod-eu-main-vpc = {
    network_name = "prod-eu-main-vpc"
    routing_mode = "GLOBAL"
    subnets = [
      {
        subnet_name           = "prod-eu-mgmt-pvt-eu-west3-subnet"
        subnet_cidr           = "10.3.0.0/20"
        subnet_region         = "europe-west3"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "prod-eu-vpc-access-pvt-eu-west3-subnet"
        subnet_cidr           = "10.3.16.0/20"
        subnet_region         = "europe-west3"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "prod-eu-kafka-pvt-eu-west3-subnet"
        subnet_cidr           = "10.3.32.0/20"
        subnet_region         = "europe-west3"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "prod-eu-postgres-pvt-eu-west3-subnet"
        subnet_cidr           = "10.3.48.0/20"
        subnet_region         = "europe-west3"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "prod-eu-gke-pvt-eu-west3-subnet"
        subnet_cidr           = "10.3.64.0/20"
        subnet_region         = "europe-west3"
        purpose               = null
        subnet_private_access = "true"
        subnet_flow_logs      = "false"
      },
      {
        subnet_name           = "prod-eu-proxy-eu-west3-subnet"
        subnet_cidr           = "10.3.128.0/22"
        subnet_region         = "europe-west3"
        purpose               = "REGIONAL_MANAGED_PROXY"
        subnet_private_access = "false"
        subnet_flow_logs      = "false"
        role                  = "ACTIVE"
      },
    ]
    secondary_ranges = {
      prod-eu-gke-pvt-eu-west3-subnet = [
        {
          range_name    = "prod-eu-gke-pod-range"
          ip_cidr_range = "10.3.80.0/20"
        },
        {
          range_name    = "prod-eu-gke-svc-range"
          ip_cidr_range = "10.3.96.0/20"
        }
      ]
    }
  }
}

# Service Project Subnet Sharing
service_project_subnet_sharing = {
  "rbn-development" = {
    "projects/rahul-management/regions/us-east4/subnetworks/dev-mgmt-pvt-us-east4-subnet"       = ["dev-mgmt-sa@rbn-development.iam.gserviceaccount.com", "dev-dataproc-exports-sa@rbn-development.iam.gserviceaccount.com", "service-828407182283@dataproc-accounts.iam.gserviceaccount.com"]
    "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet" = ["service-828407182283@dataflow-service-producer-prod.iam.gserviceaccount.com"]
    "projects/rahul-management/regions/us-east4/subnetworks/dev-kafka-pvt-us-east4-subnet"      = ["service-828407182283@gcp-sa-managedkafka.iam.gserviceaccount.com"]
    "projects/rahul-management/regions/us-east4/subnetworks/dev-postgres-pvt-us-east4-subnet"   = ["dev-postgre-sa@rbn-development.iam.gserviceaccount.com"]
    "projects/rahul-management/regions/us-east4/subnetworks/dev-gke-pvt-us-east4-subnet"        = ["dev-gke-sa@rbn-development.iam.gserviceaccount.com", "service-828407182283@container-engine-robot.iam.gserviceaccount.com", "828407182283@cloudservices.gserviceaccount.com"] # added some GCP & GKE service agents as they will require permission of the subnets to dpeloy clusters.                                                                                                                                                                   # added some GCP & GKE service agents as they will require permission of the subnets to dpeloy clusters.
  },

  # these commented code will be use after completing & confirming the Dev environment

  "rahul-production-us" = {
    "projects/rahul-management/regions/us-east4/subnetworks/prod-us-mgmt-pvt-us-east4-subnet"       = ["prod-us-mgmt-sa@rahul-production-us.iam.gserviceaccount.com", "prod-us-dataproc-exports-sa@rahul-production-us.iam.gserviceaccount.com", "service-205542412214@dataproc-accounts.iam.gserviceaccount.com", "service-205542412214@dataflow-service-producer-prod.iam.gserviceaccount.com", "prod-us-dataflow-sa@rahul-production-us.iam.gserviceaccount.com"]
    "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet" = ["service-205542412214@dataflow-service-producer-prod.iam.gserviceaccount.com", "service-205542412214@serverless-robot-prod.iam.gserviceaccount.com"]
    "projects/rahul-management/regions/us-east4/subnetworks/prod-us-postgres-pvt-us-east4-subnet"   = ["prod-us-postgre-sa@rahul-production-us.iam.gserviceaccount.com", ]
    "projects/rahul-management/regions/us-east4/subnetworks/prod-us-gke-pvt-us-east4-subnet"        = ["prod-us-gke-sa@rahul-production-us.iam.gserviceaccount.com", "service-205542412214@container-engine-robot.iam.gserviceaccount.com", "205542412214@cloudservices.gserviceaccount.com"]
  },
  "rahul-production-eu" = {
    "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-mgmt-pvt-eu-west3-subnet"       = ["prod-eu-mgmt-sa@rahul-production-eu.iam.gserviceaccount.com", "prod-eu-dataproc-exports-sa@rahul-production-eu.iam.gserviceaccount.com", "service-37685959056@dataproc-accounts.iam.gserviceaccount.com", "service-37685959056@dataflow-service-producer-prod.iam.gserviceaccount.com"]
    "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet" = ["service-37685959056@serverless-robot-prod.iam.gserviceaccount.com", "insights-cascade-handler@rahul-production-eu.iam.gserviceaccount.com"]
    "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-postgres-pvt-eu-west3-subnet"   = ["prod-eu-postgre-sa@rahul-production-eu.iam.gserviceaccount.com", "37685959056@cloudservices.gserviceaccount.com"]
    "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-gke-pvt-eu-west3-subnet"        = ["prod-eu-gke-sa@rahul-production-eu.iam.gserviceaccount.com", "service-37685959056@container-engine-robot.iam.gserviceaccount.com", "37685959056@cloudservices.gserviceaccount.com"]
  }
}

# these commented code will be use after completing & confirming the Dev environment
#network 

# svc_project_networking = {
#   dev-main-vpc = {
#     network_name                     = "dev-main-vpc"
#     routing_mode                     = "GLOBAL"
#     subnets = [
#       {
#         subnet_name           = "dev-mgmt-pvt-us-east4-subnet"
#         subnet_cidr           = "10.0.0.0/22"
#         subnet_region         = "us-east4"
#         purpose               = null
#         subnet_private_access = "true"
#         subnet_flow_logs      = "false"
#       },
#       {
#         subnet_name           = "dev-vpc-access-pvt-us-east4-subnet"
#         subnet_cidr           = "10.0.4.0/22"
#         subnet_region         = "us-east4"
#         purpose               = null
#         subnet_private_access = "true"
#         subnet_flow_logs      = "false"
#       },
#       {
#         subnet_name           = "dev-kafka-pvt-us-east4-subnet"
#         subnet_cidr           = "10.0.8.0/22"
#         subnet_region         = "us-east4"
#         purpose               = null
#         subnet_private_access = "true"
#         subnet_flow_logs      = "false"
#       },
#       {
#         subnet_name           = "dev-postgres-pvt-us-east4-subnet"
#         subnet_cidr           = "10.0.12.0/22"
#         subnet_region         = "us-east4"
#         purpose               = null
#         subnet_private_access = "true"
#         subnet_flow_logs      = "false"
#       },
#       {
#         subnet_name           = "dev-gke-pvt-us-east4-subnet"
#         subnet_cidr           = "10.0.16.0/22"
#         subnet_region         = "us-east4"
#         purpose               = null
#         subnet_private_access = "true"
#         subnet_flow_logs      = "false"
#       }
#     ]
#     secondary_ranges = {
#       dev-gke-pvt-us-east4-subnet = [
#         {
#           range_name    = "dev-gke-pod-range"
#           ip_cidr_range = "10.0.20.0/24"
#         },
#         {
#           range_name    = "dev-gke-svc-range"
#           ip_cidr_range = "10.0.22.0/24"
#         }
#       ]
#     }
#   }
# }
