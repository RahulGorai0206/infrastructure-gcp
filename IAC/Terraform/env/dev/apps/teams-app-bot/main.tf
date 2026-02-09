# Teams App Bot Infrastructure - Development Environment
#
# This stack manages the infrastructure for the Teams App Bot in the dev environment,
# including Cloud Run service, load balancers, certificates, and Pub/Sub subscriptions.
#
# Main components:
# - artifact_registry.tf: Docker image repository
# - cloud_run.tf: Teams App Bot Cloud Run service
# - pub_sub.tf: Pub/Sub topics and subscriptions
# - iam.tf: IAM bindings for service accounts
# - ext-alb.tf: External Application Load Balancer
# - int-alb.tf: Internal Application Load Balancer
# - certificate_manager.tf: External SSL certificates
# - int_certificate_manager.tf: Internal SSL certificates
# - serverless_neg.tf: Network Endpoint Groups

