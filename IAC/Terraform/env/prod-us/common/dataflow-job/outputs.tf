output "dataflow_job_details" {
  description = "Details for all deployed Dataflow jobs."
  value = {
    for key, job in module.dataflow_flex_template_job : key => {
      job_id = job.job_id
      name   = job.name
      state  = job.state
    }
  }
}
