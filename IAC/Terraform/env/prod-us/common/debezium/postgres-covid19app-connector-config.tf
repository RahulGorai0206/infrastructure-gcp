resource "kubernetes_config_map" "configmap_debezium_postgres_covid19app_connector_config" {
  metadata {
    name      = "postgres-covid19app-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-covid19app-connector-config.json" = jsonencode({
      name = "postgres-covid19app-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver4-covid19app"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "covid19app"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_covid19app_prod_v2"
        "table.include.list"                     = "covid19app.surveys,covid19app.data_retention_settings,covid19app.survery_generic_responses,covid19app.survey_locations,covid19app.survey_responses"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
