resource "kubernetes_config_map" "configmap_debezium_postgres_communication_connector_config" {
  metadata {
    name      = "postgres-communication-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-communication-connector-config.json" = jsonencode({
      name = "postgres-communication-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver3-communication"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "communication"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_communication_prod_v2"
        "table.include.list"                     = "public.announcement,public.announcement_location,public.announcement_acknowledgement,public.announcement_view,public.migrations_table,public.survey,public.survey_building_link,public.survey_response,public.survey_response_status"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
