output "artifact_registry_repos" {
  description = "The artifact registry repositories created"
  value = {
    for k, v in module.app_docker_registry : k => {
      repo_name = v.repo_name
      region    = v.region
    }
  }
}

output "service_accounts" {
  description = "The service accounts created"
  value = {
    for k, v in module.service_accounts : k => {
      email = v.email
      name  = v.name
    }
  }
}

output "cloud_run_jobs" {
  description = "The Cloud Run jobs created"
  value = {
    for k, v in module.cloud_run_jobs : k => {
      id = v.id
    }
  }
}

output "scheduler_jobs" {
  description = "The Cloud Scheduler jobs created"
  value = {
    for k, v in module.scheduler_jobs : k => {
      name     = v.scheduler_job_name
      schedule = v.scheduler_job_schedule
      state    = v.scheduler_job_state
    }
  }
}
