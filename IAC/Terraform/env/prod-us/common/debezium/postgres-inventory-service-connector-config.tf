resource "kubernetes_config_map" "configmap_debezium_postgres_inventory_service_connector_config" {
  metadata {
    name      = "postgres-inventory-service-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-inventory-service-connector-config.json" = jsonencode({
      name = "postgres-inventory-service-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver8-inventory_service"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "inventory_service"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_inventory_service_prod_v2"
        "table.include.list"                     = "inventory.stickers,inventory.sticker_batches,inventory.migrations,inventory.sticker_owners,inventory.sticker_seats"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
