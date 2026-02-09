locals {
  postgres_specific_topics = [
    "dbserver9-presence.public.domain_events",
    "dbserver10-reservation-service.reservation.employee_visits",
    "dbserver10-reservation-service.reservation.work_policy_log"
  ]
}

resource "kubernetes_config_map" "configmap_snowflake_sink_connector_postgres" {
  metadata {
    name      = "snowflake-sink-connector-postgres"
    namespace = kubernetes_namespace.kafka_connect_snowflake.metadata[0].name
  }
  data = {
    "snowflake-sink-connector-postgres.json" = jsonencode({
      name = "snowflake-sink-connector-postgres"
      config = {
        "connector.class"                         = "com.snowflake.kafka.connector.SnowflakeSinkConnector"
        "tasks.max"                               = "1"
        "topics"                                  = join(",", local.postgres_specific_topics)
        "snowflake.url.name"                      = "<SNOWFLAKE_URL>"
        "snowflake.user.name"                     = "<SNOWFLAKE_USER>"
        "snowflake.private.key"                   = "<SNOWFLAKE_PRIVATE_KEY>"
        "snowflake.role.name"                     = "KAFKA_CONNECTOR_ROLE"
        "snowflake.database.name"                 = "POSTGRES_RAW"
        "snowflake.schema.name"                   = "POSTGRES_CDC"
        "key.converter"                           = "org.apache.kafka.connect.storage.StringConverter"
        "value.converter"                         = "org.apache.kafka.connect.json.JsonConverter"
        "value.converter.schemas.enable"          = "false"
        "buffer.count.records"                    = "10000"
        "buffer.flush.time"                       = "120"
        "buffer.size.bytes"                       = "5000000"
        "snowflake.metadata.topic"                = "true"
        "snowflake.metadata.all"                  = "true"
        "snowflake.metadata.createtime"           = "true"
        "snowflake.metadata.offset.and.timestamp" = "true"
        "snowflake.enable.schematization"         = "true"
        "snowflake.ingestion.method"              = "SNOWPIPE_STREAMING"
      }
    })
  }
}
