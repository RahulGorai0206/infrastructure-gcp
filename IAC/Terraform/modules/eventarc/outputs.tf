output "trigger_id" {
  description = "The ID of the Eventarc trigger."
  value       = google_eventarc_trigger.gh.id
}


output "eventarc_transport_object" {
  description = "The name of the EVENTARC managed transport object"
  value       = google_eventarc_trigger.gh.transport
}