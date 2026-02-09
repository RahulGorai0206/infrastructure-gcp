# Staging Visit Event Handler - Development Environment
#
# This stack manages the infrastructure for the Staging Visit Event Handler Cloud Function (2nd Gen)
# in the dev environment, including Cloud Run Function service, EventArc triggers, Pub/Sub topics,
# IAM bindings, secret management, and build configurations.
#
# Main components:
# - cloud_function.tf: Cloud Run Function (2nd Gen) service configuration
# - eventarc.tf: EventArc triggers for Pub/Sub events
# - pub_sub.tf: Pub/Sub topics and subscriptions
# - iam.tf: IAM bindings for service accounts
# - secret_manger.tf: Secret Manager configurations
# - build_config.yaml: Build configuration for Cloud Functions
# - backend.tf: Terraform backend configuration
# - variables.tf: Variable definitions
# - outputs.tf: Output values
# - versions.tf: Provider version constraints
#
# This setup ensures modularity and maintainability of the infrastructure.

