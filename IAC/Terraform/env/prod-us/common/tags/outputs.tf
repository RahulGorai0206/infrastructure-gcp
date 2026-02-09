output "tag_key_names" {
  description = "A list of the short names for the created tag keys."
  value       = keys(module.google_tags.tag_keys)
}

output "tag_value_names" {
  description = "A list of the short names for the created tag values."
  value       = [for v in module.google_tags.tag_values : v.short_name]
}
