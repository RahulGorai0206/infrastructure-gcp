locals {
  # Migration-specific environment variables
  migration_env_vars = [
    {
      name  = "ENVIRONMENT_PROVIDER"
      value = "GCP"
    },
    {
      name  = "GCP_PROJECT_ID"
      value = var.project_id
    },
    {
      name  = "SERVICE_NAME"
      value = var.service_name
    }
  ]

  # Combine all environment variables
  final_env_vars = concat(local.migration_env_vars, var.env_vars)

  # Migration-specific labels
  migration_labels = merge(var.labels, {
    purpose     = "migration"
    service     = var.service_name
    environment = var.environment
  })
}

# Cloud Run Job for Migration
resource "google_cloud_run_v2_job" "migration_job" {
  name                = "${var.service_name}-migration"
  project             = var.project_id
  location            = var.location
  launch_stage        = var.launch_stage
  labels              = local.migration_labels
  deletion_protection = var.cloud_run_deletion_protection

  lifecycle {
    ignore_changes = [
      client,
      template[0].template[0].containers[0].image
    ]
  }

  template {
    labels      = local.migration_labels
    parallelism = var.parallelism
    task_count  = var.task_count

    template {
      max_retries     = var.max_retries
      service_account = var.service_account_email
      timeout         = var.timeout

      containers {
        name    = "${var.service_name}-migration"
        image   = var.image
        command = var.container_command
        args    = var.argument

        resources {
          limits = var.limits
        }

        dynamic "env" {
          for_each = local.final_env_vars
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
          for_each = var.volume_mounts
          content {
            name       = volume_mounts.value["name"]
            mount_path = volume_mounts.value["mount_path"]
          }
        }
      }

      dynamic "volumes" {
        for_each = var.volumes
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

# IAM binding for job execution
resource "google_cloud_run_v2_job_iam_member" "job_invoker" {
  for_each = toset(var.invoker_members)
  project  = var.project_id
  location = var.location
  name     = google_cloud_run_v2_job.migration_job.name
  role     = "roles/run.invoker"
  member   = each.value
}