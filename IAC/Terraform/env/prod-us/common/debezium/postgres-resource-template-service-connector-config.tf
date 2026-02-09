resource "kubernetes_config_map" "configmap_debezium_postgresql_resource_template_service_connector_config" {
  metadata {
    name      = "postgresql-resource-template-service-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgresql-resource-template-service-connector-config.json" = jsonencode({
      name = "postgresql-resource-template-service-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver11-resource-template-service"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "resource-template-service"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_resource_template_service_prod_v2"
        "table.include.list"                     = "resource-template.analytics_projection_resource_category_scd,resource-template.analytics_projection_resource_instance_scd,resource-template.analytics_projection_resource_instance_scd2,resource-template.analytics_projection_resource_reservation_state"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
