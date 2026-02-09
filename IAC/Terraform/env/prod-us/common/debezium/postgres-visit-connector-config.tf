resource "kubernetes_config_map" "configmap_debezium_postgres_visit_connector_config" {
  metadata {
    name      = "postgres-visit-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-visit-connector-config.json" = jsonencode({
      name = "postgres-visit-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver15-visit"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "visit"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_visit_prod_v2"
        "table.include.list"                     = "visit_service.event_log,visit_service.custom_form,visit_service.custom_form_fields,visit_service.custom_form_lookup,visit_service.custom_form_schema,visit_service.default_visit_type,visit_service.email_configuration,visit_service.org_visit_type,visit_service.guest_invite_checkout,visit_service.migrations_table,visit_service.org_visit_type_active_state,visit_service.visit_async_status,visit_service.visit_async_status_error_text,visit_service.guest,visit_service.guest_invite,visit_service.guest_invite_acknowledgement,visit_service.guest_invite_cancelation,visit_service.guest_invite_check_in,visit_service.guest_invite_health_checkpoint,visit_service.visit,visit_service.visit_type,visit_service.visit_join,visit_service.visit_organizer"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
