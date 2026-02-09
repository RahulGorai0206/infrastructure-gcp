resource "kubernetes_config_map" "configmap_debezium_postgres_retention_policy_service_connector_config" {
  metadata {
    name      = "postgres-retention-policy-service-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-retention-policy-service-connector-config.json" = jsonencode({
      name = "postgres-retention-policy-service-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver12-retention-policy-service"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "retention-policy-service"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_retention_policy_service_prod_v2"
        "table.include.list"                     = "retention-policy-service.retention_policy_entity"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
