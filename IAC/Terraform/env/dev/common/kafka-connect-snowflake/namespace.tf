resource "kubernetes_namespace" "kafka_connect_snowflake" {
  metadata {
    name = "kafka-connect-snowflake"
    labels = {
      name       = "kafka-connect-snowflake"
      managed-by = "terraform"
    }
  }
}
