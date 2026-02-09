# Automatic Desk Booking Service Infrastructure - Development Environment
#
# This stack manages the infrastructure for the Automatic Desk Booking Service in the dev environment,
# including Cloud Run service, IAM bindings, and artifact registry.
#
# Main components:
# - artifact_registry.tf: Docker image repository
# - cloud_run.tf: Automatic Desk Booking Service Cloud Run service
# - iam.tf: IAM bindings for service accounts
# - backend.tf: Terraform backend configuration
# - variables.tf: Variable definitions
# - outputs.tf: Output values
# - providers.tf: Provider configurations
# - versions.tf: Provider version constraints
#
# This setup ensures modularity and maintainability of the infrastructure.

