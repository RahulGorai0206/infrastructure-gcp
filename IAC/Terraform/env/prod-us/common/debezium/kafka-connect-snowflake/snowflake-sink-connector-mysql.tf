locals {
  mysql_topics = [
    "rahul.rahul.account_users",
    "rahul.rahul.accounts",
    "rahul.rahul.amenities",
    "rahul.rahul.billing_products",
    "rahul.rahul.billing_sbs_meta",
    "rahul.rahul.billing_subscription_addons",
    "rahul.rahul.billing_subscriptions",
    "rahul.rahul.booking_window_policies",
    "rahul.rahul.booking_window_policy_affected_groups",
    "rahul.rahul.booking_window_policy_affected_users",
    "rahul.rahul.booking_window_policy_locations",
    "rahul.rahul.booking_window_policy_targets",
    "rahul.rahul.campuses",
    "rahul.rahul.device_manifests",
    "rahul.rahul.devices",
    "rahul.rahul.event_booking_clients",
    "rahul.rahul.event_cancelling_clients",
    "rahul.rahul.event_confirmations",
    "rahul.rahul.event_invitees",
    "rahul.rahul.event_strikes",
    "rahul.rahul.event_times",
    "rahul.rahul.events",
    "rahul.rahul.external_accounts",
    "rahul.rahul.group_roles",
    "rahul.rahul.group_users",
    "rahul.rahul.groups",
    "rahul.rahul.integrations",
    "rahul.rahul.levels",
    "rahul.rahul.location_roles",
    "rahul.rahul.locations",
    "rahul.rahul.notification_configurations",
    "rahul.rahul.permissions",
    "rahul.rahul.policy_statements",
    "rahul.rahul.presence",
    "rahul.rahul.roles",
    "rahul.rahul.scheduling_event_attendees",
    "rahul.rahul.scheduling_event_booking_clients",
    "rahul.rahul.scheduling_event_cancelling_clients",
    "rahul.rahul.scheduling_event_confirmations",
    "rahul.rahul.scheduling_event_times",
    "rahul.rahul.scheduling_events",
    "rahul.rahul.scheduling_seat_reservation_exclusions",
    "rahul.rahul.scheduling_seat_reservations",
    "rahul.rahul.scim_user_meta",
    "rahul.rahul.seat_amenities",
    "rahul.rahul.seats",
    "rahul.rahul.setting_types",
    "rahul.rahul.settings",
    "rahul.rahul.space_amenities",
    "rahul.rahul.space_calendars",
    "rahul.rahul.space_devices",
    "rahul.rahul.spaces",
    "rahul.rahul.structural_units",
    "rahul.rahul.user_emails",
    "rahul.rahul.user_roles",
    "rahul.rahul.users",
    "rahul.rahul.workplace_service_configurations",
    "rahul.rahul.zones"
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
