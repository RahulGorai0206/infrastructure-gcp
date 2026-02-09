# Visit Draft Publisher Infrastructure - Development Environment
#
# This stack manages the infrastructure for the Visit Draft Publisher in the dev environment,
# including Cloud Run service, load balancers, certificates, DNS, EventArc triggers, Pub/Sub,
# secret management, and artifact registry.
#
# Main components:
# - artifact_registry.tf: Docker image repository
# - cloud_run.tf: Visit Draft Publisher Cloud Run service
# - ext-alb.tf: External Application Load Balancer
# - certificate_manager.tf: External SSL certificates
# - cloudflare_dns.tf: Cloudflare DNS configuration
# - eventarc.tf: EventArc triggers
# - pub_sub.tf: Pub/Sub topics and subscriptions
# - serverless_neg.tf: Network Endpoint Groups
# - secret_manger.tf: Secret Manager configurations
# - gcs.tf: Google Cloud Storage buckets
# - iam.tf: IAM bindings for service accounts
# - backend.tf: Terraform backend configuration
# - variables.tf: Variable definitions
# - outputs.tf: Output values
# - providers.tf: Provider configurations
# - versions.tf: Provider version constraints
#
# This setup ensures modularity and maintainability of the infrastructure.

