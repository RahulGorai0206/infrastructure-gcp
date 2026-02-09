# Centralized Cloudflare URL Rewrite Rules for All Dev Apps
# All query string stripping rules are managed here in one place

# KEEP IN SYNC WITH rahul.eu RULES!
# See file://./../../../prod-eu/common/cloudflare-url-rewrites/cloudflare.tf

locals {
  cloudflare_zone_id               = "blank"
  cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
  service_project_id               = "rbn-development"

  # Hosts that should have query strings stripped on all paths
  strip_query_hosts = [
    "arrivals.rahuldev.co",
    "arrivals.prod-eu.rahuldev.co",
    "boards.rahuldev.co",
    "boards.prod-eu.rahuldev.co",
    "guest.rahuldev.co",
    "guest.prod-eu.rahuldev.co",
    "shell.rahuldev.co",
    "shell.prod-eu.rahuldev.co",
    "arrivals.prod-us.rahuldev.co",
    "boards.prod-us.rahuldev.co",
    "guest.prod-us.rahuldev.co",
    "shell.prod-us.rahuldev.co",
  ]

  dashboard_hosts = [
    "dashboard.rahuldev.co",
    "dashboard.prod-eu.rahuldev.co",
    "dashboard.prod-us.rahuldev.co"
  ]

  boards_hosts = [
    "boards.rahuldev.co",
    "boards.prod-eu.rahuldev.co"
  ]

  boards_hosts_prod = [
    "boards.prod-us.rahuldev.co"
  ]

  # Dashboard paths that should have query strings stripped
  # The [^/]+ pattern matches any org slug, including "difference-engine"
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

  # Dashboard-apps route patterns (from backend_buckets and backend_services in dashboard-load-balancer)
  # These are the routes that go to dashboard-apps, not legacy dashboard-service
  # Note: Patterns do NOT include leading ^ anchor or org slug since they will be prefixed with ^/difference-engine
  # The org slug (difference-engine) is already in the expression, so patterns only need the app route
  dashboard_apps_paths = [
    "/insights(/.*)?$",                                  # insights-ui (backend_bucket)
    "/visits(/.*)?$",                                    # visits-ui (backend_bucket)
    "/schedule/(information|meeting-rooms|week)(/.*)?$", # schedule-ui (backend_bucket)
    "/setup(/.*)?$",                                     # setup-ui (backend_bucket)
    "/workplace-dashboard(/.*)?$",                       # workplace-dashboard (backend_bucket)
    "/floor-plan-manager(/.*)?$",                        # floor-plan-manager-ui (backend_bucket)
    "/workplace-management(/.*)?$",                      # workplace-management-ui (backend_bucket)
    "/tickets(/.*)?$",                                   # tickets-ui (backend_service)
    "/people(/.*)?$",                                    # people-ui (backend_service)
    "/deliveries(/.*)?$",                                # deliveries-ui (backend_service)
    "/user-upload(/.*)?$",                               # user-upload-ui (backend_service)
    "/officeV2(/.*)?$",                                  # office-ui (backend_service)
  ]

  # App route names for referer matching (simplified, without regex)
  dashboard_apps_route_names = [
    "insights",
    "visits",
    "schedule",
    "setup",
    "workplace-dashboard",
    "floor-plan-manager",
    "workplace-management",
    "tickets",
    "people",
    "deliveries",
    "user-upload",
    "officeV2",
  ]
}

resource "cloudflare_ruleset" "dev_query_stripping" {
  zone_id     = local.cloudflare_zone_id
  name        = "Dev environment query string stripping"
  description = "Strip query parameters for GCS bucket origins across all dev apps"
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
            expression = "concat(\"/develop/\", http.request.uri.path)"
          }
        }
      }
    },

    # Add trailing slash to boards (Prod)
    {
      action      = "rewrite"
      description = "Add trailing slash to boards (Prod)"
      enabled     = true
      expression  = "(http.host in {${join(" ", formatlist("\"%s\"", local.boards_hosts_prod))}})"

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

# -----------------------------------------------------------------------------
# Origin Rules for difference-engine
# -----------------------------------------------------------------------------
# Route dashboard.rahuldev.co/difference-engine/* to shell.rahuldev.co origin
# This changes the Host header so the shell LB serves the content, while
# keeping the URL as dashboard.rahuldev.co in the browser.
#
# Also routes /static/* requests to shell when the Referer indicates the user
# is on a difference-engine page (to serve shell's static assets).
# -----------------------------------------------------------------------------

resource "cloudflare_ruleset" "dev_origin_rules" {
  zone_id     = local.cloudflare_zone_id
  name        = "Dev environment origin rules"
  description = "Origin rules for routing difference-engine to shell"
  kind        = "zone"
  phase       = "http_request_origin"

  rules = [
    # Route /difference-engine/* on dashboard.rahuldev.co to shell.rahuldev.co origin
    # Only applies to dashboard-apps routes (not legacy dashboard-service routes)
    # Checks if the path contains any dashboard-apps route segment after /difference-engine
    {
      action      = "route"
      description = "Route difference-engine paths to shell origin (dashboard-apps only)"
      enabled     = true
      expression  = "(http.host eq \"dashboard.rahuldev.co\" and starts_with(http.request.uri.path, \"/difference-engine\") and (${join(" or ", [for path in local.dashboard_apps_paths : "http.request.uri.path matches \"^/difference-engine${path}\""])}))"

      action_parameters = {
        host_header = "shell.rahuldev.co"

        origin = {
          host = "shell.rahuldev.co"
        }
      }
    },
    # Route /static/* requests to shell when Referer contains /difference-engine
    # This ensures shell's static assets (JS, CSS) load correctly
    # Only applies when the referer is a dashboard-apps route (not legacy routes)
    # Simplified check: verify referer contains /difference-engine and one of the app route segments
    {
      action      = "route"
      description = "Route static assets to shell when from difference-engine (dashboard-apps only)"
      enabled     = true
      expression  = "(http.host eq \"dashboard.rahuldev.co\" and starts_with(http.request.uri.path, \"/static/\") and http.referer contains \"/difference-engine\" and (${join(" or ", [for route in local.dashboard_apps_route_names : "http.referer contains \"/difference-engine/${route}\""])}))"

      action_parameters = {
        host_header = "shell.rahuldev.co"

        origin = {
          host = "shell.rahuldev.co"
        }
      }
    }
  ]
}
