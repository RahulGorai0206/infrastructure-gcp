# -----------------------------------------------------------------------------------
# Terraform variables definition with Required Inputs for GCP Managed Kafka Cluster
# -----------------------------------------------------------------------------------

# Kafka Cluster Configuration variables
host_project_id   = "rahul-management"
svc_project_id    = "rbn-development"
kafka_subnet_name = "dev-kafka-pvt-us-east4-subnet"
region            = "us-east4"
cluster_id        = "dev-us-est4-kafka-cluster"
vcpu_count        = 3
memory_size_gib   = 12
rebalance_config  = "AUTO_REBALANCE_ON_SCALE_UP"