resource "kubernetes_config_map" "mysql_rahul_source" {
  metadata {
    name      = "mysql-rahul-source"
    namespace = "debezium"
  }
  data = {
    "mysql-rahul-source.json" = jsonencode({
      name = "mysql-rahul-source"
      config = {
        "connector.class"                                                        = "io.debezium.connector.mysql.MySqlConnector"
        "snapshot.mode"                                                          = "no_data"
        "database.hostname"                                                      = "rahul-production-aurora-cluster-cluster-db.rahul.com"
        "database.port"                                                          = "3306"
        "database.user"                                                          = "$${DB_USER}"
        "database.password"                                                      = "$${DB_PASSWORD}"
        "database.include.list"                                                  = "rahul"
        "table.include.list"                                                     = "rahul.audit_log,rahul.accounts,rahul.account_users,rahul.amenities,rahul.billing_products,rahul.billing_sbs_meta,rahul.billing_subscription_addons,rahul.billing_subscriptions,rahul.booking_window_policies,rahul.booking_window_policy_affected_groups,rahul.booking_window_policy_affected_users,rahul.booking_window_policy_locations,rahul.booking_window_policy_targets,rahul.campuses,rahul.devices,rahul.device_manifests,rahul.events,rahul.event_booking_clients,rahul.event_cancelling_clients,rahul.event_confirmations,rahul.event_invitees,rahul.event_strikes,rahul.event_times,rahul.external_accounts,rahul.groups,rahul.group_roles,rahul.group_users,rahul.integrations,rahul.levels,rahul.location_roles,rahul.locations,rahul.notification_configurations,rahul.permissions,rahul.policy_statements,rahul.presence,rahul.roles,rahul.scheduling_events,rahul.scheduling_event_attendees,rahul.scheduling_event_booking_clients,rahul.scheduling_event_cancelling_clients,rahul.scheduling_event_confirmations,rahul.scheduling_event_times,rahul.scheduling_seat_reservations,rahul.scheduling_seat_reservation_exclusions,rahul.scim_user_meta,rahul.seats,rahul.seat_amenities,rahul.setting_types,rahul.settings,rahul.spaces,rahul.space_amenities,rahul.space_calendars,rahul.space_devices,rahul.structural_units,rahul.users,rahul.user_emails,rahul.user_roles,rahul.workplace_service_configurations,rahul.zones"
        "database.server.id"                                                     = "184131"
        "database.server.name"                                                   = "dbserver1b-rahul-prod"
        "topic.prefix"                                                           = "rahul"
        "include.schema.changes"                                                 = "false"
        "schema.history.internal.kafka.bootstrap.servers"                        = "bootstrap.prod-us-east4-kafka-cluster.us-east4.managedkafka.rahul-production-us.cloud.goog:9092"
        "schema.history.internal.kafka.topic"                                    = "mysql-rahul-bi-schema-history"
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
