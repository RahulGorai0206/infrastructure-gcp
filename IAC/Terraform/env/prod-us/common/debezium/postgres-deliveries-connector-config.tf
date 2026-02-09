resource "kubernetes_config_map" "configmap_debezium_postgres_deliveries_connector_config" {
  metadata {
    name      = "postgres-deliveries-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-deliveries-connector-config.json" = jsonencode({
      name = "postgres-deliveries-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver5-deliveries"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "deliveries"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_deliveries_prod_v2"
        "table.include.list"                     = "deliveries_service.delivery,deliveries_service.magic_link,deliveries_service.migrations_table,deliveries_service.delivery_event,deliveries_service.delivery_zone,deliveries_service.recipient"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
