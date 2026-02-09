# Centralized Cloudflare URL Rewrite Rules for Prod US (rahul.com)
# All query string stripping rules are managed here in one place

locals {
  cloudflare_zone_id               = "blank" # rahul.com
  cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
  service_project_id               = "rahul-production-us"

  # Hosts that should have query strings stripped on all paths
  strip_query_hosts = [
    "arrivals.rahul.com",
    "boards.rahul.com",
    "guest.rahul.com",
    "shell.rahul.com"
  ]

  dashboard_hosts = [
    "dashboard.rahul.com"
  ]

  boards_hosts = [
    "boards.rahul.com"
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
  name        = "Combined URL Transform Rules"
  description = "Handles path rewrites for services to work with non-matching bucket names"
  kind        = "zone"
  phase       = "http_request_transform"

  rules = [
    # ------------------------------------------------------------------------------------------------
    # EXISTING STAGING RULES (Must be preserved)
    # ------------------------------------------------------------------------------------------------

    {
      action      = "rewrite"
      description = "Staging status-board - prepend /develop to static assets"
      enabled     = true
      expression  = "http.host eq \"boards.staging.rahul.com\" and http.request.uri.path contains \"static\""
      action_parameters = {
        uri = {
          path = {
            expression = "concat(\"/develop\", http.request.uri.path)"
          }
        }
      }
    },
    {
      action      = "rewrite"
      description = "Staging status-board - serve index.html for SPA routes"
      enabled     = true
      expression  = "(http.host eq \"boards.staging.rahul.com\") and not (http.request.uri.path matches \"\\.(css|js|png|jpg|jpeg|gif|svg|ico|woff|woff2|ttf|json)$\")"
      action_parameters = {
        uri = {
          path = {
            value = "/develop/index.html"
          }
        }
      }
    },
    {
      action      = "rewrite"
      description = "Rewrite extensions static S3 asset paths"
      enabled     = true
      expression  = "(http.host eq \"extensions.staging.rahul.com\" and ((http.request.uri.path matches \"^/rahul-extensions\\..*\\.js$\") or (http.request.uri.path matches \"^/rahul-extensions\\..*\\.css$\") or (http.request.uri.path matches \"^/.*\\.png$\")))"
      action_parameters = {
        uri = {
          path = {
            expression = "concat(\"/staging/public\", http.request.uri.path)"
          }
        }
      }
    },
    {
      action      = "rewrite"
      description = "Rewrite dashboard static S3 asset paths"
      enabled     = true
      expression  = "(http.host eq \"dashboard.staging.rahul.com\" and ((starts_with(http.request.uri.path, \"/appv2/\")) or (starts_with(http.request.uri.path, \"/scripts/\")) or (starts_with(http.request.uri.path, \"/static/\")) or (starts_with(http.request.uri.path, \"/styles/\")) or (starts_with(http.request.uri.path, \"/fonts/\")) or (http.request.uri.path contains \"/trumbowyg/dist/ui/icons.svg\") or (http.request.uri.path contains \"/favicon.ico\") or (starts_with(http.request.uri.path, \"/theme/\")) or (starts_with(http.request.uri.path, \"/zoomverify/\"))))"
      action_parameters = {
        uri = {
          path = {
            expression = "concat(\"/staging/public\", http.request.uri.path)"
          }
        }
      }
    },
    {
      action      = "rewrite"
      description = "Rewrite dashboard .well-known path"
      enabled     = true
      expression  = "http.host eq \"dashboard.staging.rahul.com\" and http.request.uri.path contains \"/.well-known/\""
      action_parameters = {
        uri = {
          path = {
            expression = "concat(\"/staging/public/static_resources\", http.request.uri.path)"
          }
        }
      }
    },
    {
      action      = "rewrite"
      description = "Rewrite Error Pages"
      enabled     = true
      expression  = "http.host eq \"dashboard.staging.rahul.com\" and http.request.uri.path contains \"/__error-pages/\""
      action_parameters = {
        uri = {
          path = {
            expression = "concat(\"/staging\", http.request.uri.path)"
          }
        }
      }
    },
    {
      action      = "rewrite"
      description = "Staging workplace-dashboard - root path to index.html"
      enabled     = true
      expression  = "(http.host eq \"workplace-dashboard.staging.rahul.com\") and (not http.request.uri.path matches \"\\.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot|json|xml|txt|map)$\")"
      action_parameters = {
        uri = {
          path = {
            value = "/index.html"
          }
        }
      }
    },

    # ------------------------------------------------------------------------------------------------
    # NEW PROD US RULES (Currently Disabled)
    # ------------------------------------------------------------------------------------------------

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
    },
    {
      action      = "rewrite"
      description = "Prod status-board - serve index.html for SPA routes"
      enabled     = true
      expression  = "(http.host eq \"boards.rahul.com\") and not (http.request.uri.path matches \"\\.(css|js|png|jpg|jpeg|gif|svg|ico|woff|woff2|ttf|json)$\")"
      action_parameters = {
        uri = {
          path = {
            value = "/master/index.html"
          }
        }
      }
    }
  ]
}
