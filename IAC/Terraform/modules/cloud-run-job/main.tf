/**
 * Copyright 2023 Google LLC
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

locals {
  # Central map for environment-specific settings, keyed by project_id.
  environment_settings = {
    "rbn-development" = {
      datadog_enabled        = true
      datadog_secret_name    = "projects/828407182283/secrets/staging_datadog_base"
      datadog_secret_version = "latest"
      env_secrets_config_dir = "/etc/env-secrets.d"
    }
    "rahul-production-eu" = {
      datadog_enabled        = true
      datadog_secret_name    = "projects/37685959056/secrets/prod_datadog_base"
      datadog_secret_version = "latest"
      env_secrets_config_dir = "/etc/env-secrets.d"
    }
    "rahul-production-us" = {
      datadog_enabled        = true
      datadog_secret_name    = "projects/205542412214/secrets/prod_datadog_base"
      datadog_secret_version = "latest"
      env_secrets_config_dir = "/etc/env-secrets.d"
    }
    # Add other environments here, e.g., "rbn-staging", "rbn-production".
  }

  # Look up the settings for the current project.
  current_env_settings = lookup(local.environment_settings, var.project_id, {})

  # Determine final configuration values with a clear precedence:
  # 1. Per-application override (from variables passed to the module, if not null).
  # 2. Environment-wide setting (looked up from the map).
  # 3. Static module default (a final fallback).
  final_datadog_enabled        = coalesce(var.datadog_enabled, lookup(local.current_env_settings, "datadog_enabled", null), true)
  final_datadog_secret_name    = coalesce(var.datadog_secret_name, lookup(local.current_env_settings, "datadog_secret_name", null), "datadog-secret")
  final_datadog_secret_version = coalesce(var.datadog_secret_version, lookup(local.current_env_settings, "datadog_secret_version", null), "latest")
  final_env_secrets_config_dir = coalesce(var.env_secrets_config_dir, lookup(local.current_env_settings, "env_secrets_config_dir", null), "/etc/env-secrets.d")

  # Create a map of environment variables for easy lookup to check for an override.
  env_vars_map = { for env in var.env_vars : env.name => env.value }

  # Determine the mount path. Use ENV_SECRETS_CONFIG_DIR if provided, otherwise use the resolved default.
  secrets_mount_path = lookup(local.env_vars_map, "ENV_SECRETS_CONFIG_DIR", local.final_env_secrets_config_dir)

  # Conditionally define the DD_SERVICE environment variable if not already set.
  datadog_env_var = local.final_datadog_enabled && lookup(local.env_vars_map, "DD_SERVICE", null) == null ? [
    {
      name  = "DD_SERVICE"
      value = coalesce(var.datadog_service_name, var.name)
    }
  ] : []
  # Conditionally define default GCP environment variables if not already set.
  gcp_env_vars = [
    for v in [
      { name = "ENVIRONMENT_PROVIDER", value = "GCP" },
      { name = "GCP_PROJECT_ID", value = var.project_id }
    ] : v if lookup(local.env_vars_map, v.name, null) == null
  ]
  all_env_vars = concat(var.env_vars, local.datadog_env_var, local.gcp_env_vars)

  # Conditionally construct the Datadog volume.
  datadog_volume = local.final_datadog_enabled && local.final_datadog_secret_name != null ? [
    {
      name               = "datadog-secret"
      cloud_sql_instance = {}
      gcs                = {}
      secret = {
        secret_name = local.final_datadog_secret_name
        items = [{
          path    = "00_datadog.json"
          version = local.final_datadog_secret_version
        }]
      }
    }
  ] : []
  all_volumes = concat(var.volumes, local.datadog_volume)

  # Conditionally construct the Datadog volume mount.
  datadog_volume_mount = local.final_datadog_enabled && local.final_datadog_secret_name != null ? [
    {
      name       = "datadog-secret"
      mount_path = "${local.secrets_mount_path}/00_datadog"
    }
  ] : []
  all_volume_mounts = concat(var.volume_mounts, local.datadog_volume_mount)
}

resource "google_cloud_run_v2_job" "job" {
  name                = var.name
  project             = var.project_id
  location            = var.location
  launch_stage        = var.launch_stage
  labels              = var.labels
  deletion_protection = var.cloud_run_deletion_protection

  lifecycle {
    ignore_changes = [
      client
    ]
  }
  template {
    labels      = var.labels
    parallelism = var.parallelism
    task_count  = var.task_count

    template {
      max_retries     = var.max_retries
      service_account = var.service_account_email
      timeout         = var.timeout

      containers {
        name    = var.name
        image   = var.image
        command = var.container_command
        args    = var.argument

        resources {
          limits = var.limits
        }

        dynamic "env" {
          for_each = local.all_env_vars
          content {
            name  = env.value["name"]
            value = env.value["value"]
          }
        }

        dynamic "env" {
          for_each = var.env_secret_vars
          content {
            name = env.value["name"]
            dynamic "value_source" {
              for_each = env.value.value_source
              content {
                secret_key_ref {
                  secret  = value_source.value.secret_key_ref["secret"]
                  version = value_source.value.secret_key_ref["version"]
                }
              }
            }
          }
        }

        dynamic "volume_mounts" {
          for_each = local.all_volume_mounts
          content {
            name       = volume_mounts.value["name"]
            mount_path = volume_mounts.value["mount_path"]
          }
        }
      }

      dynamic "volumes" {
        for_each = local.all_volumes
        content {
          name = volumes.value["name"]

          dynamic "cloud_sql_instance" {
            for_each = volumes.value.cloud_sql_instance != null && try(volumes.value.cloud_sql_instance.instances, null) != null ? [volumes.value.cloud_sql_instance.instances] : []
            content {
              instances = try(volumes.value.cloud_sql_instance.instances, [])
            }
          }

          dynamic "gcs" {
            for_each = volumes.value.gcs != null && try(volumes.value.gcs.bucket, null) != null ? [volumes.value.gcs.bucket] : []
            content {
              bucket    = volumes.value.gcs.bucket
              read_only = volumes.value.gcs.read_only
            }
          }
          dynamic "secret" {
            for_each = volumes.value.secret != null ? [volumes.value.secret] : []
            content {
              secret = secret.value.secret_name

              dynamic "items" {
                for_each = secret.value.items
                content {
                  path    = items.value.path
                  version = items.value.version
                }
              }
            }
          }
        }
      }

      dynamic "vpc_access" {
        for_each = var.vpc_access[*]
        content {
          connector = vpc_access.value.connector
          egress    = vpc_access.value.egress
          dynamic "network_interfaces" {
            for_each = vpc_access.value.network_interfaces[*]
            content {
              network    = network_interfaces.value.network
              subnetwork = network_interfaces.value.subnetwork
              tags       = network_interfaces.value.tags
            }
          }
        }
      }
    }
  }
}
