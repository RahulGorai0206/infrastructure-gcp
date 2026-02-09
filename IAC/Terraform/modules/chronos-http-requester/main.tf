# ============================================================================
# Locals
# ============================================================================

locals {
  # Normalize configs with default secret_name
  normalized_configs = [
    for cfg in var.configs : merge(cfg, {
      secret_name = cfg.secret_name != null ? cfg.secret_name : var.default_secret_name
    })
  ]

  configs_map = { for cfg in local.normalized_configs : cfg.name => cfg }

  # Deduplicate secrets: create one secret per unique secret_name
  unique_secrets = {
    for secret_name in distinct([for cfg in local.normalized_configs : cfg.secret_name]) :
    secret_name => { secret_name = secret_name }
  }

  # Shell script that executes in Cloud Run job
  # Supports:
  # - Custom shell variables via SHELL_VARIABLES (JSON map of var names to shell commands)
  # - Placeholder substitution in REQUEST_BODY using {VARIABLE_NAME} syntax
  shell_command = <<-EOT
    # Install jq
    apt-get update -q && apt-get install -y -q jq

    if [ -z "$URL" ]; then
      echo "Error: URL environment variable must be set." >&2
      exit 1
    fi

    JSON_FILE="/secrets/config.json"

    # Execute custom shell variables if provided
    if [ -n "$SHELL_VARIABLES" ]; then
      echo "Executing custom shell variables..."

      while IFS= read -r var_name; do
        # Validate variable name (only uppercase letters, numbers, underscores)
        if ! echo "$var_name" | grep -Eq '^[A-Z_][A-Z0-9_]*$'; then
          echo "Error: Invalid variable name '$var_name'" >&2
          exit 1
        fi

        shell_cmd=$(echo "$SHELL_VARIABLES" | jq -r --arg k "$var_name" '.[$k]')
        echo "Executing: $var_name=$shell_cmd"

        if ! var_value=$(sh -c "$shell_cmd" 2>&1); then
          echo "Error: Failed to execute command for $var_name" >&2
          echo "Command: $shell_cmd" >&2
          echo "Output: $var_value" >&2
          exit 1
        fi

        if [ -z "$var_value" ]; then
          echo "Error: Variable $var_name is empty" >&2
          exit 1
        fi

        export "$var_name=$var_value"
        echo "$var_name: $var_value"
      done <<EOF
$(echo "$SHELL_VARIABLES" | jq -r 'keys[]')
EOF

      # Substitute placeholders in REQUEST_BODY
      if [ -n "$REQUEST_BODY" ]; then
        if echo "$REQUEST_BODY" | grep -q '{[A-Z_]*}'; then
          echo "Substituting placeholders in request body..."
          result="$REQUEST_BODY"

          while IFS= read -r var_name; do
            var_value=$(printenv "$var_name")
            result=$(echo "$result" | awk -v val="$var_value" -v name="$var_name" '{
              gsub("{" name "}", val)
              print
            }')
          done <<EOF
$(echo "$SHELL_VARIABLES" | jq -r 'keys[]')
EOF

          REQUEST_BODY="$result"
        fi
      fi
    fi

    # Build curl arguments
    set -- -s -w '%%{http_code}' -X "$${METHOD:-GET}"

    if [ -f "$JSON_FILE" ]; then
      while IFS= read -r key; do
        VALUE=$(jq -r --arg k "$key" '.[$k]' "$JSON_FILE")
        set -- "$@" -H "$key: $VALUE"
      done <<EOF
$(jq -r 'keys[]' "$JSON_FILE")
EOF
    fi

    # Log request details
    echo "Request URL: $URL"
    echo "Request Method: $${METHOD:-GET}"
    if [ -n "$REQUEST_BODY" ]; then
      echo "Request Body: $REQUEST_BODY"
    fi
    echo "---"

    # Execute HTTP request
    RESPONSE_FILE=$(mktemp)

    if [ -n "$REQUEST_BODY" ]; then
      HTTP_CODE=$(printf '%s' "$REQUEST_BODY" | curl "$@" --data-binary @- -o "$RESPONSE_FILE" "$URL")
    else
      HTTP_CODE=$(curl "$@" -o "$RESPONSE_FILE" "$URL")
    fi

    cat "$RESPONSE_FILE"
    rm -f "$RESPONSE_FILE"

    echo ""
    echo "HTTP Status Code: $HTTP_CODE"

    if [ "$HTTP_CODE" -lt 200 ] || [ "$HTTP_CODE" -ge 300 ]; then
      echo "Error: Request failed with HTTP status code $HTTP_CODE" >&2
      exit 1
    fi
  EOT
}

# ============================================================================
# Service Accounts
# ============================================================================

resource "google_service_account" "chronos_run_sa" {
  project      = var.project_id
  account_id   = "chronos-requester-run-sa"
  display_name = "Service Account for Chronos Requester Cloud Run Jobs"
}

resource "google_service_account" "chronos_scheduler_sa" {
  project      = var.project_id
  account_id   = "chronos-scheduler-invoker-sa"
  display_name = "Service Account for Chronos Scheduler Invocation"
}

# ============================================================================
# IAM Permissions
# ============================================================================

resource "google_project_iam_member" "scheduler_run_invoker" {
  project = var.project_id
  role    = "roles/run.invoker"
  member  = "serviceAccount:${google_service_account.chronos_scheduler_sa.email}"
}

resource "google_service_account_iam_member" "scheduler_sa_user" {
  service_account_id = google_service_account.chronos_run_sa.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.chronos_scheduler_sa.email}"
}

# ============================================================================
# Secrets Management
# ============================================================================

resource "google_secret_manager_secret" "secret" {
  for_each = local.unique_secrets

  project   = var.project_id
  secret_id = each.value.secret_name

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "secret_version" {
  for_each = local.unique_secrets

  secret      = google_secret_manager_secret.secret[each.key].id
  secret_data = jsonencode({}) # Populate manually via Secret Manager UI
}

resource "google_secret_manager_secret_iam_member" "secret_accessor" {
  for_each = local.unique_secrets

  project    = var.project_id
  secret_id  = each.value.secret_name
  role       = "roles/secretmanager.secretAccessor"
  member     = "serviceAccount:${google_service_account.chronos_run_sa.email}"
  depends_on = [google_secret_manager_secret.secret]
}

# ============================================================================
# Cloud Run Jobs
# ============================================================================

resource "google_cloud_run_v2_job" "chronos_http_requester_job" {
  for_each = local.configs_map

  project             = var.project_id
  name                = "chronos-http-requester-${each.key}"
  location            = var.region
  deletion_protection = var.deletion_protection

  depends_on = [
    google_secret_manager_secret_version.secret_version,
    google_secret_manager_secret_iam_member.secret_accessor
  ]

  template {
    template {
      service_account = google_service_account.chronos_run_sa.email
      max_retries     = each.value.max_retries

      containers {
        image   = "google/cloud-sdk:slim"
        command = ["/bin/sh"]
        args    = ["-c", local.shell_command]

        env {
          name  = "URL"
          value = each.value.url
        }

        env {
          name  = "METHOD"
          value = each.value.method
        }

        dynamic "env" {
          for_each = each.value.request_body != null ? [1] : []
          content {
            name  = "REQUEST_BODY"
            value = each.value.request_body
          }
        }

        dynamic "env" {
          for_each = each.value.shell_variables != null ? [1] : []
          content {
            name  = "SHELL_VARIABLES"
            value = jsonencode(each.value.shell_variables)
          }
        }

        volume_mounts {
          name       = "secrets"
          mount_path = "/secrets"
        }
      }

      volumes {
        name = "secrets"
        secret {
          secret = each.value.secret_name
          items {
            version = "latest"
            path    = "config.json"
          }
        }
      }

      vpc_access {
        egress = "ALL_TRAFFIC"
        network_interfaces {
          network    = var.vpc_network_self_link
          subnetwork = var.vpc_subnetwork_self_link
        }
      }
    }
  }
}

# ============================================================================
# Cloud Scheduler Jobs
# ============================================================================

resource "google_cloud_scheduler_job" "chronos_scheduler_job" {
  for_each = local.configs_map

  project     = var.project_id
  name        = "chronos-scheduler-${each.key}"
  region      = var.region
  description = "Triggers the ${each.key} Cloud Run job"
  schedule    = each.value.schedule
  time_zone   = each.value.time_zone
  paused      = each.value.paused

  http_target {
    uri = "https://run.googleapis.com/v2/${google_cloud_run_v2_job.chronos_http_requester_job[each.key].id}:run"

    oauth_token {
      service_account_email = google_service_account.chronos_scheduler_sa.email
      scope                 = "https://www.googleapis.com/auth/cloud-platform"
    }
  }
}
