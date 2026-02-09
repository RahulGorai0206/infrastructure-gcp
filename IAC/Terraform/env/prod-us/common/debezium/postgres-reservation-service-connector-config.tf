resource "kubernetes_config_map" "configmap_debezium_postgres_reservation_service_connector_config" {
  metadata {
    name      = "postgres-reservation-service-connector-config"
    namespace = "debezium"
  }
  data = {
    "postgres-reservation-service-connector-config.json" = jsonencode({
      name = "postgres-reservation-service-connector-config"
      config = {
        "connector.class"                        = "io.debezium.connector.postgresql.PostgresConnector"
        "topic.prefix"                           = "dbserver10-reservation-service"
        "database.hostname"                      = "apps-prod-cluster-db.rahul.com"
        "database.port"                          = "6432"
        "database.dbname"                        = "reservation-service"
        "database.prepareThreshold"              = "0"
        "database.preparedStatementCacheQueries" = "0"
        "database.user"                          = "$${DB_USER}"
        "database.password"                      = "$${DB_PASSWORD}"
        "plugin.name"                            = "pgoutput"
        "publication.name"                       = "dbz_publication"
        "slot.name"                              = "slot_reservation_service_prod_v3"
        "table.include.list"                     = "reservation.reservation_visibility_settings,reservation.employee_visits,reservation.employee_visit_confirmations,reservation.employee_visit_schedules,reservation.work_areas,reservation.work_area_desks,reservation.onsites_visit_confirmation_type,reservation.onsites_visit_confirmation_type_v2,reservation.activity_notifications_v1,reservation.auto_desk_booking_process_failure_report,reservation.auto_desk_booking_user_failure_report,reservation.custom_working_hours,reservation.custom_working_hours_time_range,public.domain_events,reservation.employee_visit_users,reservation.external_favorite_user,reservation.guideline,public.migrations,reservation.work_policy_log_backup,reservation.activity_v1,reservation.activity_joiners_v1,reservation.work_policy_v1,reservation.work_policy_log"
        "errors.max.retries"                     = "-1"
        "slot.retry.delay.ms"                    = "600000"
        "database.initial.statements"            = "DISCARD ALL;"
        "snapshot.mode"                          = "no_data"
      }
    })
  }
}
