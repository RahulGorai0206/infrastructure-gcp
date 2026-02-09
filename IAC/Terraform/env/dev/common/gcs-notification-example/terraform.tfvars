project_id = "rbn-development"

gcs_notifications = {
  example_notiffication = {
    bucket_name       = "bucket-name"
    pubsub_topic_name = "topic-name"
    event_types       = ["OBJECT_FINALIZE"]
    custom_attributes = {
      image_type = "jpeg" #Example
    }
  }
}
