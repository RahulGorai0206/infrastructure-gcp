locals {
  all_criteria = length(var.matching_criteria) > 0 ? var.matching_criteria : (
    var.event_filter_type != null ? [{
      attribute = "type"
      value     = var.event_filter_type
      operator  = null
    }] : []
  )
}

resource "google_eventarc_trigger" "gh" {
  project         = var.project_id
  location        = var.location
  name            = var.trigger_name
  labels          = var.labels
  service_account = var.service_account_email

  destination {
    cloud_run_service {
      service = var.destination_run_service
      region  = var.destination_run_region
      path    = var.destination_run_path
    }
  }

  dynamic "matching_criteria" {
    for_each = local.all_criteria
    content {
      attribute = matching_criteria.value.attribute
      value     = matching_criteria.value.value
      operator  = lookup(matching_criteria.value, "operator", null)
    }
  }

  dynamic "transport" {
    for_each = var.pubsub_topic != null ? [1] : []
    content {
      pubsub {
        topic = var.pubsub_topic
      }
    }
  }
}
