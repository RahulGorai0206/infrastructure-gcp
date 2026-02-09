output "job_id" {
  description = "The unique ID of the created Dataflow job."
  value       = google_dataflow_flex_template_job.dataflow.id
}

output "name" {
  description = "The name of the Dataflow job."
  value       = google_dataflow_flex_template_job.dataflow.name
}

output "state" {
  description = "The current state of the Dataflow job."
  value       = google_dataflow_flex_template_job.dataflow.state
}

output "effective_labels" {
  description = "All labels present on the resource."
  value       = google_dataflow_flex_template_job.dataflow.effective_labels
}