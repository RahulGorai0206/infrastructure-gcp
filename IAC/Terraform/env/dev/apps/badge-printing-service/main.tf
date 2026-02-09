# Badge Printing Service Infrastructure - Development Environment
#
# This stack manages the infrastructure for the Badge Printing Service in the dev environment,
# including Cloud Run service, load balancers, certificates, DNS, secret management, and Pub/Sub subscriptions.
#
# Main components:
# - artifact_registry.tf: Docker image repository
# - cloud_run.tf: Badge Printing Service Cloud Run service
# - ext-alb.tf: External Application Load Balancer
# - certificate_manager.tf: External SSL certificates
# - cloudflare_dns.tf: Cloudflare DNS configuration
# - serverless_neg.tf: Network Endpoint Groups
# - secrets.tf: Secret Manager configurations
# - iam.tf: IAM bindings for service accounts
# - backend.tf: Terraform backend configuration
# - variables.tf: Variable definitions
# - outputs.tf: Output values
# - providers.tf: Provider configurations
# - versions.tf: Provider version constraints
#
# This setup ensures modularity and maintainability of the infrastructure.

