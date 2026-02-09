resource "kubernetes_config_map" "configmap_debezium_postgres_presence_connector_config" {
  metadata {
    name      = "postgres-presence-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-presence-connector-config.json" = jsonencode({
      name = "postgres-presence-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver9-presence"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "presence"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_presence_prod_v2"
        "table.include.list"                     = "public.domain_events,public.cidr,public.building_cidr,public.migrations_table"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
