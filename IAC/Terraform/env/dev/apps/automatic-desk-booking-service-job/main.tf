# Automatic Desk Booking Service Job Infrastructure - Development Environment
#
# This stack manages the infrastructure for the Automatic Desk Booking Service Job
# Cloud Run Job in the dev environment, including Cloud Run Job service, schedulers,
# IAM bindings, and artifact registry.
#
# Main components:
# - artifact_registry.tf: Docker image repository
# - cloud_run_job.tf: Cloud Run Job service configuration
# - scheduler_jobs.tf: Cloud Scheduler jobs (if applicable)
# - iam.tf: IAM bindings for service accounts
# - backend.tf: Terraform backend configuration
# - variables.tf: Variable definitions
# - outputs.tf: Output values
# - providers.tf: Provider configurations
# - versions.tf: Provider version constraints
#
# This setup ensures modularity and maintainability of the infrastructure.

