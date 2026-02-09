# Federation Draft Infrastructure - Development Environment
#
# This stack manages the infrastructure for the Federation Draft in the dev environment,
# including Cloud Run service, Pub/Sub topics and subscriptions, IAM bindings, and artifact registry.
#
# Main components:
# - artifact_registry.tf: Docker image repository
# - cloud_run.tf: Federation Draft Cloud Run service
# - pub_sub.tf: Pub/Sub topics and subscriptions
# - serverless_neg.tf: Network Endpoint Groups
# - iam.tf: IAM bindings for service accounts
# - backend.tf: Terraform backend configuration
# - variables.tf: Variable definitions
# - outputs.tf: Output values
# - providers.tf: Provider configurations
# - versions.tf: Provider version constraints
#
# This setup ensures modularity and maintainability of the infrastructure.

