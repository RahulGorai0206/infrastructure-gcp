# Federation Custom Resource Policy Enforcer Infrastructure - Development Environment
#
# This stack manages the infrastructure for the Federation Custom Resource Policy Enforcer in the dev environment,
# including Cloud Run service, Cloud Run Job, IAM bindings, and artifact registry.
#
# Main components:
# - artifact_registry.tf: Docker image repository
# - cloud_run.tf: Federation Custom Resource Policy Enforcer Cloud Run service
# - cloud_run_job.tf: Cloud Run Job configuration
# - iam.tf: IAM bindings for service accounts
# - backend.tf: Terraform backend configuration
# - variables.tf: Variable definitions
# - outputs.tf: Output values
# - providers.tf: Provider configurations
# - versions.tf: Provider version constraints
#
# This setup ensures modularity and maintainability of the infrastructure.

