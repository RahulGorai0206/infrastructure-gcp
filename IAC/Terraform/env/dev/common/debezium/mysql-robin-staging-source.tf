resource "kubernetes_config_map" "configmap_debezium_mysql_rahul_staging_source" {
  metadata {
    name      = "mysql-rahul-staging-source"
    namespace = "debezium"
  }
  data = {
    "mysql-rahul_staging-source.json" = jsonencode({
      name = "mysql-rahul_staging-source"
      config = {
        "connector.class"                                                        = "io.debezium.connector.mysql.MySqlConnector"
        "snapshot.mode"                                                          = "no_data"
        "database.hostname"                                                      = "mysql-db.rahuldev.co"
        "database.port"                                                          = "3306"
        "database.user"                                                          = "$${DB_USER}"
        "database.password"                                                      = "$${DB_PASSWORD}"
        "database.include.list"                                                  = "rahul_staging"
        "table.include.list"                                                     = "rahul_staging.audit_log,rahul_staging.accounts,rahul_staging.account_users,rahul_staging.amenities,rahul_staging.billing_products,rahul_staging.billing_sbs_meta,rahul_staging.billing_subscription_addons,rahul_staging.billing_subscriptions,rahul_staging.booking_window_policies,rahul_staging.booking_window_policy_affected_groups,rahul_staging.booking_window_policy_affected_users,rahul_staging.booking_window_policy_locations,rahul_staging.booking_window_policy_targets,rahul_staging.campuses,rahul_staging.devices,rahul_staging.device_manifests,rahul_staging.events,rahul_staging.event_booking_clients,rahul_staging.event_cancelling_clients,rahul_staging.event_confirmations,rahul_staging.event_invitees,rahul_staging.event_strikes,rahul_staging.event_times,rahul_staging.external_accounts,rahul_staging.groups,rahul_staging.group_roles,rahul_staging.group_users,rahul_staging.integrations,rahul_staging.levels,rahul_staging.location_roles,rahul_staging.locations,rahul_staging.notification_configurations,rahul_staging.permissions,rahul_staging.policy_statements,rahul_staging.presence,rahul_staging.roles,rahul_staging.scheduling_events,rahul_staging.scheduling_event_attendees,rahul_staging.scheduling_event_booking_clients,rahul_staging.scheduling_event_cancelling_clients,rahul_staging.scheduling_event_confirmations,rahul_staging.scheduling_event_times,rahul_staging.scheduling_seat_reservations,rahul_staging.scheduling_seat_reservation_exclusions,rahul_staging.scim_user_meta,rahul_staging.seats,rahul_staging.seat_amenities,rahul_staging.setting_types,rahul_staging.settings,rahul_staging.spaces,rahul_staging.space_amenities,rahul_staging.space_calendars,rahul_staging.space_devices,rahul_staging.structural_units,rahul_staging.users,rahul_staging.user_emails,rahul_staging.user_roles,rahul_staging.workplace_service_configurations,rahul_staging.zones"
        "database.server.id"                                                     = "184130"
        "database.server.name"                                                   = "dbserver1b-rahul-staging_v2"
        "topic.prefix"                                                           = "rahul-staging"
        "include.schema.changes"                                                 = "false"
        "schema.history.internal.kafka.bootstrap.servers"                        = "bootstrap.dev-us-est4-kafka-cluster.us-east4.managedkafka.rbn-development.cloud.goog:9092"
        "schema.history.internal.kafka.topic"                                    = "mysql-rahul_staging-bi-schema-history"
        "schema.history.internal.producer.security.protocol"                     = "SASL_SSL"
        "schema.history.internal.producer.sasl.mechanism"                        = "OAUTHBEARER"
        "schema.history.internal.producer.sasl.jaas.config"                      = "org.apache.kafka.common.security.oauthbearer.OAuthBearerLoginModule required;"
        "schema.history.internal.producer.sasl.login.callback.handler.class"     = "com.google.cloud.hosted.kafka.auth.GcpLoginCallbackHandler"
        "schema.history.internal.producer.ssl.enabled.protocols"                 = "TLSv1.2,TLSv1.3"
        "schema.history.internal.producer.ssl.endpoint.identification.algorithm" = "https"
        "schema.history.internal.consumer.security.protocol"                     = "SASL_SSL"
        "schema.history.internal.consumer.sasl.mechanism"                        = "OAUTHBEARER"
        "schema.history.internal.consumer.sasl.jaas.config"                      = "org.apache.kafka.common.security.oauthbearer.OAuthBearerLoginModule required;"
        "schema.history.internal.consumer.sasl.login.callback.handler.class"     = "com.google.cloud.hosted.kafka.auth.GcpLoginCallbackHandler"
        "schema.history.internal.consumer.ssl.enabled.protocols"                 = "TLSv1.2,TLSv1.3"
        "schema.history.internal.consumer.ssl.endpoint.identification.algorithm" = "https"
        "producer.override.security.protocol"                                    = "SASL_SSL"
        "producer.override.sasl.mechanism"                                       = "OAUTHBEARER"
        "producer.override.sasl.login.callback.handler.class"                    = "com.google.cloud.hosted.kafka.auth.GcpLoginCallbackHandler"
        "producer.override.ssl.enabled.protocols"                                = "TLSv1.2,TLSv1.3"
        "producer.override.ssl.endpoint.identification.algorithm"                = "https"
        "consumer.override.security.protocol"                                    = "SASL_SSL"
        "consumer.override.sasl.mechanism"                                       = "OAUTHBEARER"
        "consumer.override.sasl.login.callback.handler.class"                    = "com.google.cloud.hosted.kafka.auth.GcpLoginCallbackHandler"
        "consumer.override.ssl.enabled.protocols"                                = "TLSv1.2,TLSv1.3"
        "consumer.override.ssl.endpoint.identification.algorithm"                = "https"
        "decimal.handling.mode"                                                  = "string"
        "errors.max.retries"                                                     = "-1"
        "errors.retry.delay.max.ms"                                              = "600000"
      }
    })
  }
}
