# Slack App Infrastructure - Development Environment
#
# This stack manages the infrastructure for the Slack App in the dev environment,
# including Cloud Run service, load balancers, certificates, and Pub/Sub subscriptions.
#
# Main components:
# - artifact_registry.tf: Docker image repository
# - cloud_run.tf: Slack App Cloud Run service
# - pub_sub.tf: Pub/Sub topics and subscriptions
# - iam.tf: IAM bindings for service accounts
# - ext-alb.tf: External Application Load Balancer
# - certificate_manager.tf: SSL certificates
# - serverless_neg.tf: Network Endpoint Groups

