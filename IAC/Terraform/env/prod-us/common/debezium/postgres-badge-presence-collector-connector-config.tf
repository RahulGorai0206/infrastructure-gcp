resource "kubernetes_config_map" "configmap_debezium_postgres_badge_presence_collector_connector_config" {
  metadata {
    name      = "postgres-badge-presence-collector-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-badge-presence-collector-connector-config.json" = jsonencode({
      name = "postgres-badge-presence-collector-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver2-badge-presence-collector"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "badge-presence-collector"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_badge_presence_collector_prod_v2"
        "table.include.list"                     = "badge-presence-collector.domain_events,badge-presence-collector.athena_health_parsed_files,badge-presence-collector.athena_health_presence_history,badge-presence-collector.upload_failed_records,badge-presence-collector.upload_init,badge-presence-collector.athena_health_presence,badge-presence-collector.kisi_lock_mappings,badge-presence-collector.knex_migrations,badge-presence-collector.knex_migrations_lock,badge-presence-collector.openpath_accounts,badge-presence-collector.openpath_events,badge-presence-collector.openpath_lock_mappings,badge-presence-collector.upload,badge-presence-collector.upload_processed_records,badge-presence-collector.upload_stats"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
