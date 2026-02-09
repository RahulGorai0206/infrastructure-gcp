dataflow_jobs = {
  "pubsub_to_gcs_production" = {
    name                    = "production-event-pipeline"
    container_spec_gcs_path = "gs://gcp-production-eu-west3-rahul-data-lake/templates/data-pipeline.json"
    temp_gcs_location       = "gs://gcp-production-eu-west3-rahul-data-lake/tmp"
    staging_location        = "gs://gcp-production-eu-west3-rahul-data-lake/production"
    parameters = {
      input_subscription  = "projects/rahul-production-eu/subscriptions/production-event-pipeline-queue"
      output_url          = "gs://gcp-production-eu-west3-rahul-data-lake/"
      window_size_sec     = "60"
      file_prefix         = "production"
      file_suffix         = ".json"
      pubsub_topic_prefix = "production"
    }
    labels = {
      "env" = "prod-eu"
    }
    transform_name_mappin        = ""
    max_workers                  = 2
    num_workers                  = 1
    on_delete                    = "drain"
    skip_wait_on_job_termination = true
    project                      = "rahul-production-eu"
    region                       = "europe-west3"
    service_account_email        = "prod-eu-dataflow-sa@rahul-production-eu.iam.gserviceaccount.com"
    network                      = "projects/rahul-management/global/networks/prod-eu-main-vpc"
    subnetwork                   = "https://www.googleapis.com/compute/v1/projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-mgmt-pvt-eu-west3-subnet"
    machine_type                 = "n2-standard-2"
    ip_configuration             = "WORKER_IP_PRIVATE"
    additional_experiments       = ["streaming_mode_exactly_once"]
    enable_streaming_engine      = true
  },
}
