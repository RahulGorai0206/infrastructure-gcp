service_project_id = "rahul-production-us"

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "work-location-google-message-enricher-queue-prod" = {
    topic_name = "work-location-google-message-enricher-queue-prod"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  }
}
