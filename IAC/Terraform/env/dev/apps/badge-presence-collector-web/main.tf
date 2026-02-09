# Badge Presence Collector Web Infrastructure - Development Environment
#
# This stack manages the infrastructure for the Badge Presence Collector Web in the dev environment,
# including Cloud Run service, load balancers, certificates, DNS, and Pub/Sub subscriptions.
#
# Main components:
# - artifact_registry.tf: Docker image repository
# - cloud_run.tf: Badge Presence Collector Web Cloud Run service
# - ext-alb.tf: External Application Load Balancer
# - int-alb.tf: Internal Application Load Balancer
# - certificate_manager.tf: External SSL certificates
# - int_certificate_manager.tf: Internal SSL certificates
# - cloudflare_dns.tf: Cloudflare DNS configuration
# - serverless_neg.tf: Network Endpoint Groups
# - iam.tf: IAM bindings for service accounts
# - backend.tf: Terraform backend configuration
# - variables.tf: Variable definitions
# - outputs.tf: Output values
# - providers.tf: Provider configurations
# - versions.tf: Provider version constraints
#
# This setup ensures modularity and maintainability of the infrastructure.

