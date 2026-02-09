locals {
  mysql_topics = [
    "rahul-staging.rahul_staging.account_users",
    "rahul-staging.rahul_staging.accounts",
    "rahul-staging.rahul_staging.amenities",
    "rahul-staging.rahul_staging.billing_products",
    "rahul-staging.rahul_staging.billing_sbs_meta",
    "rahul-staging.rahul_staging.billing_subscription_addons",
    "rahul-staging.rahul_staging.billing_subscriptions",
    "rahul-staging.rahul_staging.booking_window_policies",
    "rahul-staging.rahul_staging.booking_window_policy_affected_groups",
    "rahul-staging.rahul_staging.booking_window_policy_affected_users",
    "rahul-staging.rahul_staging.booking_window_policy_locations",
    "rahul-staging.rahul_staging.booking_window_policy_targets",
    "rahul-staging.rahul_staging.campuses",
    "rahul-staging.rahul_staging.device_manifests",
    "rahul-staging.rahul_staging.devices",
    "rahul-staging.rahul_staging.event_booking_clients",
    "rahul-staging.rahul_staging.event_cancelling_clients",
    "rahul-staging.rahul_staging.event_confirmations",
    "rahul-staging.rahul_staging.event_invitees",
    "rahul-staging.rahul_staging.event_strikes",
    "rahul-staging.rahul_staging.event_times",
    "rahul-staging.rahul_staging.events",
    "rahul-staging.rahul_staging.external_accounts",
    "rahul-staging.rahul_staging.group_roles",
    "rahul-staging.rahul_staging.group_users",
    "rahul-staging.rahul_staging.groups",
    "rahul-staging.rahul_staging.integrations",
    "rahul-staging.rahul_staging.levels",
    "rahul-staging.rahul_staging.location_roles",
    "rahul-staging.rahul_staging.locations",
    "rahul-staging.rahul_staging.notification_configurations",
    "rahul-staging.rahul_staging.permissions",
    "rahul-staging.rahul_staging.policy_statements",
    "rahul-staging.rahul_staging.presence",
    "rahul-staging.rahul_staging.roles",
    "rahul-staging.rahul_staging.scheduling_event_attendees",
    "rahul-staging.rahul_staging.scheduling_event_booking_clients",
    "rahul-staging.rahul_staging.scheduling_event_cancelling_clients",
    "rahul-staging.rahul_staging.scheduling_event_confirmations",
    "rahul-staging.rahul_staging.scheduling_event_times",
    "rahul-staging.rahul_staging.scheduling_events",
    "rahul-staging.rahul_staging.scheduling_seat_reservation_exclusions",
    "rahul-staging.rahul_staging.scheduling_seat_reservations",
    "rahul-staging.rahul_staging.scim_user_meta",
    "rahul-staging.rahul_staging.seat_amenities",
    "rahul-staging.rahul_staging.seats",
    "rahul-staging.rahul_staging.setting_types",
    "rahul-staging.rahul_staging.settings",
    "rahul-staging.rahul_staging.space_amenities",
    "rahul-staging.rahul_staging.space_calendars",
    "rahul-staging.rahul_staging.space_devices",
    "rahul-staging.rahul_staging.spaces",
    "rahul-staging.rahul_staging.structural_units",
    "rahul-staging.rahul_staging.user_emails",
    "rahul-staging.rahul_staging.user_roles",
    "rahul-staging.rahul_staging.users",
    "rahul-staging.rahul_staging.workplace_service_configurations",
    "rahul-staging.rahul_staging.zones"
  ]
}

resource "kubernetes_config_map" "configmap_snowflake_sink_connector_mysql" {
  metadata {
    name      = "snowflake-sink-connector-mysql"
    namespace = "debezium"
  }
  data = {
    "snowflake-sink-connector-mysql.json" = jsonencode({
      name = "snowflake-sink-connector-mysql"
      config = {
        "connector.class"                         = "com.snowflake.kafka.connector.SnowflakeSinkConnector"
        "tasks.max"                               = "1"
        "topics"                                  = join(",", local.mysql_topics)
        "snowflake.url.name"                      = "<SNOWFLAKE_URL>"
        "snowflake.user.name"                     = "<SNOWFLAKE_USER>"
        "snowflake.private.key"                   = "<SNOWFLAKE_PRIVATE_KEY>"
        "snowflake.role.name"                     = "KAFKA_CONNECTOR_ROLE"
        "snowflake.database.name"                 = "MYSQL_RAW"
        "snowflake.schema.name"                   = "MYSQL_CDC"
        "key.converter"                           = "org.apache.kafka.connect.storage.StringConverter"
        "value.converter"                         = "org.apache.kafka.connect.json.JsonConverter"
        "value.converter.schemas.enable"          = "false"
        "buffer.count.records"                    = "10000"
        "buffer.flush.time"                       = "120"
        "buffer.size.bytes"                       = "5000000"
        "snowflake.metadata.topic"                = "true"
        "snowflake.metadata.all"                  = "true"
        "snowflake.metadata.createtime"           = "true"
        "snowflake.metadata.offset.and.timestamp" = "true"
        "snowflake.enable.schematization"         = "true"
        "snowflake.ingestion.method"              = "SNOWPIPE_STREAMING"
      }
    })
  }
}
