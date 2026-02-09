import {
  to = kubernetes_service.service_debezium_debezium_kafka_connect_mysql
  id = "debezium/debezium-kafka-connect-mysql"
}

import {
  to = kubernetes_stateful_set.statefulset_debezium_debezium_kafka_connect_mysql
  id = "debezium/debezium-kafka-connect-mysql"
}

import {
  to = kubernetes_service.service_debezium_debezium_kafka_connect_postgres
  id = "debezium/debezium-kafka-connect-postgres"
}

import {
  to = kubernetes_stateful_set.statefulset_debezium_debezium_kafka_connect_postgres
  id = "debezium/debezium-kafka-connect-postgres"
}

import {
  to = kubernetes_config_map.configmap_debezium_mysql_rahul_staging_source
  id = "debezium/mysql-rahul-staging-source"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_atlas_connector_config
  id = "debezium/postgres-atlas-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_badge_presence_collector_connector_config
  id = "debezium/postgres-badge-presence-collector-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_communication_connector_config
  id = "debezium/postgres-communication-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_covid19app_connector_config
  id = "debezium/postgres-covid19app-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_deliveries_connector_config
  id = "debezium/postgres-deliveries-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_device_status_connector_config
  id = "debezium/postgres-device-status-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_draft_connector_config
  id = "debezium/postgres-draft-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_inventory_service_connector_config
  id = "debezium/postgres-inventory-service-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_presence_connector_config
  id = "debezium/postgres-presence-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_reservation_service_connector_config
  id = "debezium/postgres-reservation-service-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_retention_policy_service_connector_config
  id = "debezium/postgres-retention-policy-service-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_ticket_connector_config
  id = "debezium/postgres-ticket-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_user_connector_config
  id = "debezium/postgres-user-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_visit_connector_config
  id = "debezium/postgres-visit-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgres_workflow_connector_config
  id = "debezium/postgres-workflow-connector-config"
}

import {
  to = kubernetes_config_map.configmap_debezium_postgresql_resource_template_service_connector_config
  id = "debezium/postgresql-resource-template-service-connector-config"
}
