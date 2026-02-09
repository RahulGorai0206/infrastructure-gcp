# Centralized Cloudflare URL Rewrite Rules for All Prod EU Apps
# All query string stripping rules are managed here in one place

# KEEP IN SYNC WITH prod-eu.rahuldev.co RULES!
# See file://./../../../dev/common/cloudflare-url-rewrites/cloudflare.tf

locals {
  cloudflare_zone_id               = "blank"
  cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
  service_project_id               = "rahul-production-eu"

  # Hosts that should have query strings stripped on all paths
  strip_query_hosts = [
    "arrivals.rahul.eu",
    "boards.rahul.eu",
    "guest.rahul.eu",
    "shell.rahul.eu"
  ]

  dashboard_hosts = [
    "dashboard.rahul.eu"
  ]

  boards_hosts = [
    "boards.rahul.eu"
  ]

  # Dashboard paths that should have query strings stripped
  strip_query_dashboard_paths = [
    "^/[^/]+/insights(/.*)?$",
    "^/[^/]+/visits(/.*)?$",
    "^/[^/]+/schedule/(information|meeting-rooms|week)(/.*)?$",
    "^/[^/]+/setup(/.*)?$",
    "^/[^/]+/workplace-dashboard(/.*)?$",
    "^/[^/]+/floor-plan-manager(/.*)?$",
  ]

  # Dashboard paths that need a trailing slash added
  trailing_slash_dashboard_paths = [
    "^(/[^/]+/insights)$",
    "^(/[^/]+/visits)$",
    "^(/[^/]+/schedule/(information|meeting-rooms|week))$",
    "^(/[^/]+/setup)$",
    "^(/[^/]+/workplace-dashboard)$",
    "^(/[^/]+/floor-plan-manager)$",
    "^(/[^/]+/workplace-management)$",
  ]
}

resource "cloudflare_ruleset" "query_stripping" {
  zone_id     = local.cloudflare_zone_id
  name        = "Prod EU environment query string stripping"
  description = "Strip query parameters for GCS bucket origins across all prod-eu apps"
  kind        = "zone"
  phase       = "http_request_transform"

  rules = [
    # Strip query parameters for all GCS bucket origins
    {
      action      = "rewrite"
      description = "Strip all query params for GCS bucket origins"
      enabled     = true
      expression  = "(http.host in {${join(" ", formatlist("\"%s\"", local.strip_query_hosts))}} or (http.host in {${join(" ", formatlist("\"%s\"", local.dashboard_hosts))}} and (${join(" or ", formatlist("http.request.uri.path matches \"%s\"", local.strip_query_dashboard_paths))})))"

      action_parameters = {
        uri = {
          query = {
            value = ""
          }
        }
      }
    },

    # Add trailing slash to UI paths that require it
    {
      action      = "rewrite"
      description = "Add trailing slash to UI paths that require it"
      enabled     = true
      expression  = "(http.host in {${join(" ", formatlist("\"%s\"", local.dashboard_hosts))}} and (${join(" or ", formatlist("http.request.uri.path matches \"%s\"", local.trailing_slash_dashboard_paths))}))"

      action_parameters = {
        uri = {
          path = {
            expression = "concat(http.request.uri.path, \"/\")"
          }
        }
      }
    },

    # Add trailing slash to boards
    {
      action      = "rewrite"
      description = "Add trailing slash to boards"
      enabled     = true
      expression  = "(http.host in {${join(" ", formatlist("\"%s\"", local.boards_hosts))}})"

      action_parameters = {
        uri = {
          path = {
            expression = "concat(\"/master/\", http.request.uri.path)"
          }
        }
      }
    }
  ]
}
