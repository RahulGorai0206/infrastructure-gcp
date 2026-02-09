output "tag_keys" {
  description = "A map of the created tag keys, indexed by their short name."
  value       = google_tags_tag_key.key
}

output "tag_values" {
  description = "A map of the created tag values, indexed by their composite key.value name."
  value       = google_tags_tag_value.value
}
