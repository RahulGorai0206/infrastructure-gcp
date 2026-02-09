resource "kubernetes_config_map" "configmap_debezium_postgres_device_status_connector_config" {
  metadata {
    name      = "postgres-device-status-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-device-status-connector-config.json" = jsonencode({
      name = "postgres-device-status-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver6-device_status"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "device_status"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_device_status_prod_v2"
        "table.include.list"                     = "device_status.device_event_latest,device_status.device_latest_notification,device_status.migrations"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
