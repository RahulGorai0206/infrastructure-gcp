locals {
  parent = var.project_id != null ? "projects/${var.project_id}" : "organizations/${var.organization_id}"
}

resource "google_tags_tag_key" "key" {
  for_each = var.tags

  parent     = local.parent
  short_name = each.key

  description = each.value.description != null ? each.value.description : "Managed by Terraform for the ${each.key} tag."

  lifecycle {
    precondition {
      condition     = (var.project_id != null && var.organization_id == null) || (var.project_id == null && var.organization_id != null)
      error_message = "Module Error: Exactly one of 'project_id' or 'organization_id' must be specified."
    }
  }
}

locals {
  flattened_tags = merge([
    for key_name, key_data in var.tags : {
      for value_object in key_data.values :
      "${key_name}.${value_object.short_name}" => {
        key_name          = key_name
        value_short_name  = value_object.short_name
        value_description = value_object.description
      }
    }
  ]...)
}

resource "google_tags_tag_value" "value" {
  for_each = local.flattened_tags

  parent     = google_tags_tag_key.key[each.value.key_name].id
  short_name = each.value.value_short_name

  description = each.value.value_description != null ? each.value.value_description : null
}
