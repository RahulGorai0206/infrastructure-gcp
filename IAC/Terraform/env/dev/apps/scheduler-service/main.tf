# Scheduler Service Infrastructure - Development Environment
#
# This stack manages the infrastructure for the Scheduler Service in the dev environment,
# including Cloud Run service, load balancers, certificates, DNS, and Pub/Sub subscriptions.
#
# Main components:
# - artifact_registry.tf: Docker image repository
# - cloud_run.tf: Scheduler Service Cloud Run service
# - int-alb.tf: Internal Application Load Balancer
# - int_certificate_manager.tf: Internal SSL certificates
# - cloudflare_dns.tf: Cloudflare DNS configuration
# - serverless_neg.tf: Network Endpoint Groups
# - pub_sub.tf: Pub/Sub topics and subscriptions
# - iam.tf: IAM bindings for service accounts
# - backend.tf: Terraform backend configuration
# - variables.tf: Variable definitions
# - outputs.tf: Output values
# - providers.tf: Provider configurations
# - versions.tf: Provider version constraints
#
# This setup ensures modularity and maintainability of the infrastructure.

