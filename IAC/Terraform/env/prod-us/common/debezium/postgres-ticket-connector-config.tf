resource "kubernetes_config_map" "configmap_debezium_postgres_ticket_connector_config" {
  metadata {
    name      = "postgres-ticket-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-ticket-connector-config.json" = jsonencode({
      name = "postgres-ticket-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver13-ticket"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "ticket"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_ticket_prod_v2"
        "table.include.list"                     = "ticket.form,ticket.agg_calendar_event_message_job,ticket.answer,ticket.calendar_event_message,ticket.choice,ticket.completed_form,ticket.group_membership_replica,ticket.kysely_migration,ticket.kysely_migration_lock,ticket.option,ticket.synced_space_event_per_ticket,ticket.test_table,ticket.ticket_group_assignee,ticket.ticket_key_prefix,ticket.ticket_regards_calendar_event_and_space,ticket.ticket_regards_entity,ticket.ticket_user_assignee,ticket.workflow_group_assignee,ticket.workflow_user_assignee,ticket.question,ticket.ticket,ticket.workflow,ticket.workflow_category,ticket.workflow_version,ticket.workflow_available_for_entity,ticket.entity_hierarchy_replica"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
