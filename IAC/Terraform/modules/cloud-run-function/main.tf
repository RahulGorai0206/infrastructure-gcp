# Copyright 2025 Rahul Powered
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

data "google_compute_default_service_account" "default" {
  count   = !var.create_service_account && var.service_account == null ? 1 : 0
  project = var.project_id
}

resource "google_service_account" "sa" {
  count        = var.create_service_account ? 1 : 0
  project      = var.project_id
  account_id   = "${substr("${var.name}-${var.location}", 0, 27)}-sa"
  display_name = "Service account for ${var.name} in ${var.location}"
}

resource "google_project_iam_member" "roles" {
  for_each = toset(var.service_account_project_roles)
  project  = var.project_id
  role     = each.key
  member   = "serviceAccount:${local.service_account_email}"
}

locals {
  service_account_email = (
    var.create_service_account ? google_service_account.sa[0].email : (
      var.service_account != null ? var.service_account : data.google_compute_default_service_account.default[0].email
    )
  )
}

resource "google_cloud_run_v2_service" "main" {
  provider = google-beta

  project              = var.project_id
  name                 = var.name
  location             = var.location
  description          = var.description
  labels               = var.service_labels
  annotations          = var.service_annotations
  ingress              = var.ingress
  invoker_iam_disabled = var.invoker_iam_disabled
  launch_stage         = var.launch_stage
  custom_audiences     = var.custom_audiences
  deletion_protection  = var.deletion_protection

  dynamic "scaling" {
    for_each = var.service_scaling[*]
    content {
      min_instance_count    = scaling.value.min_instance_count
      max_instance_count    = scaling.value.max_instance_count
      scaling_mode          = scaling.value.scaling_mode
      manual_instance_count = scaling.value.manual_instance_count
    }
  }

  template {
    revision                         = var.revision
    labels                           = var.template_labels
    annotations                      = var.template_annotations
    timeout                          = var.timeout
    service_account                  = local.service_account_email
    execution_environment            = var.execution_environment
    encryption_key                   = var.encryption_key
    max_instance_request_concurrency = var.max_instance_request_concurrency
    session_affinity                 = var.session_affinity

    dynamic "scaling" {
      for_each = var.template_scaling[*]
      content {
        min_instance_count = scaling.value.min_instance_count
        max_instance_count = scaling.value.max_instance_count
      }
    }

    dynamic "vpc_access" {
      for_each = var.vpc_access != null ? [var.vpc_access] : []
      content {
        connector = vpc_access.value.connector
        egress    = vpc_access.value.egress
        dynamic "network_interfaces" {
          for_each = vpc_access.value.network_interfaces
          content {
            network    = network_interfaces.value.network
            subnetwork = network_interfaces.value.subnetwork
            tags       = network_interfaces.value.tags
          }
        }
      }
    }

    dynamic "containers" {
      for_each = [var.container]
      content {
        name           = containers.value.name
        image          = containers.value.image
        base_image_uri = containers.value.base_image_uri
        command        = containers.value.command
        args           = containers.value.args
        working_dir    = containers.value.working_dir

        dynamic "ports" {
          for_each = containers.value.ports
          content {
            name           = ports.value.name
            container_port = ports.value.container_port
          }
        }

        resources {
          limits            = containers.value.resources.limits
          cpu_idle          = containers.value.resources.cpu_idle
          startup_cpu_boost = containers.value.resources.startup_cpu_boost
        }

        dynamic "startup_probe" {
          for_each = containers.value.startup_probe != null ? [containers.value.startup_probe] : []
          content {
            failure_threshold     = startup_probe.value.failure_threshold
            initial_delay_seconds = startup_probe.value.initial_delay_seconds
            timeout_seconds       = startup_probe.value.timeout_seconds
            period_seconds        = startup_probe.value.period_seconds

            dynamic "http_get" {
              for_each = startup_probe.value.http_get != null ? [startup_probe.value.http_get] : []
              content {
                path = http_get.value.path
                port = http_get.value.port
                dynamic "http_headers" {
                  for_each = http_get.value.http_headers
                  content {
                    name  = http_headers.value.name
                    value = http_headers.value.value
                  }
                }
              }
            }
            dynamic "tcp_socket" {
              for_each = startup_probe.value.tcp_socket != null ? [startup_probe.value.tcp_socket] : []
              content {
                port = tcp_socket.value.port
              }
            }
          }
        }

        dynamic "liveness_probe" {
          for_each = containers.value.liveness_probe != null ? [containers.value.liveness_probe] : []
          content {
            failure_threshold     = liveness_probe.value.failure_threshold
            initial_delay_seconds = liveness_probe.value.initial_delay_seconds
            timeout_seconds       = liveness_probe.value.timeout_seconds
            period_seconds        = liveness_probe.value.period_seconds
            dynamic "http_get" {
              for_each = liveness_probe.value.http_get != null ? [liveness_probe.value.http_get] : []
              content {
                path = http_get.value.path
                port = http_get.value.port
              }
            }
            dynamic "tcp_socket" {
              for_each = liveness_probe.value.tcp_socket != null ? [liveness_probe.value.tcp_socket] : []
              content {
                port = tcp_socket.value.port
              }
            }
          }
        }

        dynamic "env" {
          for_each = merge(
            {
              "ENVIRONMENT_PROVIDER" = { value = "GCP", secret = null },
              "GCP_PROJECT_ID"       = { value = var.project_id, secret = null }
            },
            { for k, v in var.container.env_vars : k => { value = v, secret = null } },
            { for k, v in var.container.env_secret_vars : k => { value = null, secret = v } }
          )
          content {
            name  = env.key
            value = env.value.value
            dynamic "value_source" {
              for_each = env.value.secret != null ? [env.value.secret] : []
              content {
                secret_key_ref {
                  secret  = value_source.value.secret
                  version = value_source.value.version
                }
              }
            }
          }
        }

        dynamic "volume_mounts" {
          for_each = containers.value.volume_mounts
          content {
            name       = volume_mounts.value.name
            mount_path = volume_mounts.value.mount_path
          }
        }
      }
    }
  }
  dynamic "build_config" {
    for_each = var.build_config != null ? [var.build_config] : []
    content {
      source_location          = build_config.value.source_location
      function_target          = build_config.value.function_target
      image_uri                = build_config.value.image_uri
      base_image               = build_config.value.base_image
      enable_automatic_updates = build_config.value.enable_automatic_updates
      environment_variables    = build_config.value.environment_variables
      service_account          = build_config.value.service_account
    }
  }

  lifecycle {
    ignore_changes = [
      client_version,
      client,
      build_config[0].environment_variables,
      build_config[0].image_uri,
      build_config[0].source_location,
      template[0].revision,
      template[0].containers[0].image,
      template[0].containers[0].base_image_uri,
    ]
  }
}

