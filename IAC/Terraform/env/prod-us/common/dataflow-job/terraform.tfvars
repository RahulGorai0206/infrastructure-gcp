dataflow_jobs = {
  "pubsub_to_gcs_production" = {
    name                    = "production-event-pipeline"
    container_spec_gcs_path = "gs://gcp-production-us-east4-rahul-data-lake/templates/data-pipeline.json"
    parameters = {
      staging_location    = "gs://gcp-production-us-east4-rahul-data-lake/staging"
      input_subscription  = "projects/rahul-production-us/subscriptions/production-event-pipeline-queue"
      output_url          = "gs://gcp-production-us-east4-rahul-data-lake/"
      window_size_sec     = "60"
      file_prefix         = "production"
      file_suffix         = ".json"
      pubsub_topic_prefix = "production"
    }
    labels = {
      "env" = "prod-us"
    }
    transform_name_mapping       = {}
    max_workers                  = 50
    num_workers                  = 1
    on_delete                    = "drain"
    skip_wait_on_job_termination = true
    project                      = "rahul-production-us"
    region                       = "us-east4"
    service_account_email        = "prod-us-dataflow-sa@rahul-production-us.iam.gserviceaccount.com"
    network                      = "projects/rahul-management/global/networks/prod-us-main-vpc"
    subnetwork                   = "https://www.googleapis.com/compute/v1/projects/rahul-management/regions/us-east4/subnetworks/prod-us-mgmt-pvt-us-east4-subnet"
    machine_type                 = "n2d-standard-4"
    ip_configuration             = "WORKER_IP_PRIVATE"
    additional_experiments       = ["streaming_mode_exactly_once"]
    enable_streaming_engine      = true
  },
}
