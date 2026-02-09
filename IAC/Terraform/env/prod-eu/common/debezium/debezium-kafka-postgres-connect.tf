resource "kubernetes_service" "service_debezium_debezium_kafka_connect_postgres" {
  metadata {
    name      = "debezium-kafka-connect-postgres"
    namespace = "debezium"
  }
  spec {
    cluster_ip = "None"
    port {
      name        = "rest-api"
      port        = 8083
      target_port = 8083
      protocol    = "TCP"
    }
    selector = {
      app = "kafka-connect-postgres"
    }
  }
  wait_for_load_balancer = false
}

resource "kubernetes_stateful_set" "statefulset_debezium_debezium_kafka_connect_postgres" {
  metadata {
    name      = "debezium-kafka-connect-postgres"
    namespace = "debezium"
  }
  wait_for_rollout = true
  spec {
    replicas = 3
    selector {
      match_labels = {
        app = "kafka-connect-postgres"
      }
    }
    service_name = "debezium-kafka-connect-postgres"
    template {
      metadata {
        labels = {
          app = "kafka-connect-postgres"
        }
      }
      spec {
        service_account_name             = "kafka-connect-sa"
        automount_service_account_token  = false
        enable_service_links             = false
        termination_grace_period_seconds = 120
        container {
          name              = "kafka-connect"
          image             = "us-east4-docker.pkg.dev/rbn-development/debezium-kafka-gar/prod-debezium-connect-postgres-mysql:v1.0.0"
          image_pull_policy = "Always"
          env {
            name  = "KAFKA_HEAP_OPTS"
            value = "-Xms2500m -Xmx6500m"
          }
          env {
            name  = "BOOTSTRAP_SERVERS"
            value = "bootstrap.prod-eu-west3-kafka-cluster.europe-west3.managedkafka.rahul-production-eu.cloud.goog:9092"
          }
          env {
            name  = "GROUP_ID"
            value = "debezium-connect-postgres-cluster"
          }
          env {
            name  = "CONFIG_STORAGE_TOPIC"
            value = "debezium_connect_configs_postgres"
          }
          env {
            name  = "OFFSET_STORAGE_TOPIC"
            value = "debezium_connect_offsets_postgres"
          }
          env {
            name  = "STATUS_STORAGE_TOPIC"
            value = "debezium_connect_status_postgres"
          }
          env {
            name  = "CONNECT_TOPIC_CREATION_GROUPS_CONFIGS_CLEANUP_POLICY"
            value = "compact"
          }
          env {
            name  = "CONNECT_TOPIC_CREATION_GROUPS_OFFSETS_CLEANUP_POLICY"
            value = "compact"
          }
          env {
            name  = "CONNECT_TOPIC_CREATION_GROUPS_STATUS_CLEANUP_POLICY"
            value = "compact"
          }
          env {
            name  = "KEY_CONVERTER"
            value = "org.apache.kafka.connect.json.JsonConverter"
          }
          env {
            name  = "VALUE_CONVERTER"
            value = "org.apache.kafka.connect.json.JsonConverter"
          }
          env {
            name  = "CONNECT_CONFIG_STORAGE_REPLICATION_FACTOR"
            value = "3"
          }
          env {
            name  = "CONNECT_OFFSET_STORAGE_REPLICATION_FACTOR"
            value = "3"
          }
          env {
            name  = "CONNECT_STATUS_STORAGE_REPLICATION_FACTOR"
            value = "3"
          }
          env {
            name  = "CONNECT_SECURITY_PROTOCOL"
            value = "SASL_SSL"
          }
          env {
            name  = "CONNECT_SASL_MECHANISM"
            value = "OAUTHBEARER"
          }
          env {
            name  = "CONNECT_SASL_JAAS_CONFIG"
            value = "org.apache.kafka.common.security.oauthbearer.OAuthBearerLoginModule required;"
          }
          env {
            name  = "CONNECT_SASL_LOGIN_CALLBACK_HANDLER_CLASS"
            value = "com.google.cloud.hosted.kafka.auth.GcpLoginCallbackHandler"
          }
          env {
            name  = "CONNECT_PRODUCER_SECURITY_PROTOCOL"
            value = "SASL_SSL"
          }
          env {
            name  = "CONNECT_PRODUCER_SASL_MECHANISM"
            value = "OAUTHBEARER"
          }
          env {
            name  = "CONNECT_PRODUCER_SASL_JAAS_CONFIG"
            value = "org.apache.kafka.common.security.oauthbearer.OAuthBearerLoginModule required;"
          }
          env {
            name  = "CONNECT_PRODUCER_SASL_LOGIN_CALLBACK_HANDLER_CLASS"
            value = "com.google.cloud.hosted.kafka.auth.GcpLoginCallbackHandler"
          }
          env {
            name  = "CONNECT_PRODUCER_MAX_REQUEST_SIZE"
            value = "3000000"
          }
          env {
            name  = "CONNECT_CONSUMER_SECURITY_PROTOCOL"
            value = "SASL_SSL"
          }
          env {
            name  = "CONNECT_CONSUMER_SASL_MECHANISM"
            value = "OAUTHBEARER"
          }
          env {
            name  = "CONNECT_CONSUMER_SASL_JAAS_CONFIG"
            value = "org.apache.kafka.common.security.oauthbearer.OAuthBearerLoginModule required;"
          }
          env {
            name  = "CONNECT_CONSUMER_SASL_LOGIN_CALLBACK_HANDLER_CLASS"
            value = "com.google.cloud.hosted.kafka.auth.GcpLoginCallbackHandler"
          }
          port {
            container_port = 8083
            name           = "connect-rest"
          }
          liveness_probe {
            failure_threshold = 3
            http_get {
              path = "/connectors"
              port = 8083
            }
            initial_delay_seconds = 120
            period_seconds        = 30
            timeout_seconds       = 5
          }
          readiness_probe {
            failure_threshold = 3
            http_get {
              path = "/connectors"
              port = 8083
            }
            initial_delay_seconds = 60
            period_seconds        = 15
            timeout_seconds       = 5
          }
          resources {
            limits = {
              cpu    = "2500m"
              memory = "12Gi"
            }
            requests = {
              cpu    = "1000m"
              memory = "8Gi"
            }
          }
          security_context {
            run_as_non_root            = true
            allow_privilege_escalation = false
            run_as_user                = 1001
          }
        }
        container {
          name              = "connector-setup"
          image             = "us-east4-docker.pkg.dev/rbn-development/debezium-kafka-gar/prod-curl-with-jq:v1.0.0"
          image_pull_policy = "Always"
          command = [
            "/bin/sh",
            "-c",
            "${file("${path.module}/connector-setup.sh")}\n${file("${path.module}/connector-monitoring.sh")}\nmain",
          ]
          env {
            name = "DB_USER"
            value_from {
              secret_key_ref {
                key  = "DB_USER"
                name = "debezium-db-credentials"
              }
            }
          }
          env {
            name = "DB_PASSWORD"
            value_from {
              secret_key_ref {
                key  = "DB_PASSWORD"
                name = "debezium-db-credentials"
              }
            }
          }
          env {
            name  = "ENVIRONMENT"
            value = "production"
          }
          env {
            name = "DD_API_KEY"
            value_from {
              secret_key_ref {
                key  = "DD_API_KEY"
                name = "kafka-connect-monitoring"
              }
            }
          }
          env {
            name = "DD_API_URL"
            value_from {
              secret_key_ref {
                key  = "DD_API_URL"
                name = "kafka-connect-monitoring"
              }
            }
          }
          env {
            name = "POLL_INTERVAL"
            value_from {
              secret_key_ref {
                key  = "POLL_INTERVAL"
                name = "kafka-connect-monitoring"
              }
            }
          }
          resources {
            limits = {
              cpu    = "100m"
              memory = "64Mi"
            }
            requests = {
              cpu    = "25m"
              memory = "32Mi"
            }
          }
          volume_mount {
            mount_path = "/config/"
            name       = "connector-config-volume"
            read_only  = true
          }
        }
        volume {
          name = "connector-config-volume"
          projected {
            sources {
              config_map {
                name = "postgres-atlas-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgres-badge-presence-collector-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgres-communication-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgres-covid19app-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgres-deliveries-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgres-device-status-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgres-draft-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgres-inventory-service-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgres-presence-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgres-reservation-service-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgresql-resource-template-service-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgres-retention-policy-service-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgres-ticket-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgres-user-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgres-visit-connector-config"
              }
            }
            sources {
              config_map {
                name = "postgres-workflow-connector-config"
              }
            }
          }
        }
      }
    }
  }
}
