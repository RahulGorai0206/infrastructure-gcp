terraform {
  backend "gcs" {
    bucket = "prod-us-tf-state-us-east4-gcs"
    prefix = "gcp-deployment/terraform/env/prod-us/common/debezium/kafka-connect-snowflake"
  }
}
