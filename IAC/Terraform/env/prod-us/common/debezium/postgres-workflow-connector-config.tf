resource "kubernetes_config_map" "configmap_debezium_postgres_workflow_connector_config" {
  metadata {
    name      = "postgres-workflow-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-workflow-connector-config.json" = jsonencode({
      name = "postgres-workflow-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver16-workflow"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "workflow"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_workflow_prod_v2"
        "table.include.list"                     = "public.workflow_configuration,public.workflow_configuration_archived,public.workflow_configuration_association,public.workflow_decision_body,public.workflow_decision_entity_association,public.workflow_decision_person_association,public.workflow_decision_root,public.workflow_group_configuration,public.workflow_group_Task_configuration_join_table,public.workflow_outcome_configuration,public.workflow_side_effect_configuration,public.migrations_table,public.workflow_side_effect_configuration_archived,public.workflow_task_configuration"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
