service_project_id = "rbn-development"

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "work-location-google-message-enricher-queue-staging" = {
    topic_name = "work-location-google-message-enricher-queue-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}
