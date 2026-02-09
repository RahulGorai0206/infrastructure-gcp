resource "kubernetes_config_map" "configmap_debezium_postgres_user_connector_config" {
  metadata {
    name      = "postgres-user-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-user-connector-config.json" = jsonencode({
      name = "postgres-user-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver14-user"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "user"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_user_prod_v2"
        "table.include.list"                     = "user_service.auth_session,user_service.team_membership,user_service.team_root"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
