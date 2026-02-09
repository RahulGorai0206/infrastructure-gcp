resource "kubernetes_config_map" "configmap_debezium_postgres_draft_connector_config" {
  metadata {
    name      = "postgres-draft-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-draft-connector-config.json" = jsonencode({
      name = "postgres-draft-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver7-draft"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "draft"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_draft_prod_v2"
        "table.include.list"                     = "draft.assignment_queue_users,draft.domain_events,draft.draft_change_types,draft.draft_changes,draft.draft_settings,draft.draft_settings_types,draft.migrations,draft.drafts"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
