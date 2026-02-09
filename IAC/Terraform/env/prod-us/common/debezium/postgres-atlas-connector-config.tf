resource "kubernetes_config_map" "configmap_debezium_postgres_atlas_connector_config" {
  metadata {
    name      = "postgres-atlas-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-atlas-connector-config.json" = jsonencode({
      name = "postgres-atlas-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver1-atlas"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "atlas"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_atlas_prod_v2"
        "table.include.list"                     = "atlas.layers,atlas.markers,public.migrations,public.migrations_lock,atlas.style_spec_cache,atlas.organization_floorplans"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
