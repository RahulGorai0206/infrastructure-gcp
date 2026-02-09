# -----------------------------------------------------------------------------------
# Terraform variables definition with Required Inputs for GCP Managed Kafka Cluster
# -----------------------------------------------------------------------------------

# Kafka Cluster Configuration variables
host_project_id   = "rahul-management"
svc_project_id    = "rahul-production-us"
kafka_subnet_name = "prod-us-kafka-pvt-us-east4-subnet"
region            = "us-east4"
cluster_id        = "prod-us-east4-kafka-cluster"
vcpu_count        = 3
memory_size_gib   = 12
rebalance_config  = "AUTO_REBALANCE_ON_SCALE_UP"

# kafka Topics Configuration variables
# kafka_topics = {
#   "topic_01" = {
#     topic_id           = "debezium_connect_status_postgres"
#     partition_count    = 5
#     replication_factor = 3
#     configs            = {
#         "cleanup.policy" = "compact"
#     }
#   },
#   "topic_02" = {
#     topic_id           = "debezium_connect_status_mysql"
#     partition_count    = 5
#     replication_factor = 3
#     configs            = {
#         "cleanup.policy" = "compact"
#     }
#   },
#   "topic_03" = {
#     topic_id           = "debezium_connect_offsets_postgres"
#     partition_count    = 25
#     replication_factor = 3
#     configs            = {
#         "cleanup.policy" = "compact"
#     }
#   },
#   "topic_04" = {
#     topic_id           = "debezium_connect_offsets_mysql"
#     partition_count    = 25
#     replication_factor = 3
#     configs            = {
#         "cleanup.policy" = "compact"
#     }
#   },
#   "topic_05" = {
#     topic_id           = "debezium_connect_configs_postgres"
#     partition_count    = 1
#     replication_factor = 3
#     configs            = {
#         "cleanup.policy" = "compact"
#     }
#   },
#   "topic_06" = {
#     topic_id           = "debezium_connect_configs_mysql"
#     partition_count    = 1
#     replication_factor = 3
#     configs            = {
#         "cleanup.policy" = "compact"
#     }
#   },
#   "topic_07" = {
#     topic_id           = "BI-PostgreSQL"
#     partition_count    = 1
#     replication_factor = 3
#   },
#   "topic_08" = {
#     topic_id           = "__remote_log_metadata"
#     partition_count    = 50
#     replication_factor = 3
#     configs            = {
#         "remote.storage.enable" = "false",
#         "cleanup.policy"        = "delete",
#         "retention.ms"          = "-1"
#     }
#   }
# }
