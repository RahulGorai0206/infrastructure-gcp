dataflow_jobs = {
  "pubsub_to_gcs_staging" = {
    name                    = "staging-event-pipeline"
    container_spec_gcs_path = "gs://staging-rahul-data-lake/templates/data-pipeline.json"
    temp_gcs_location       = "gs://staging-rahul-data-lake/tmp"
    staging_location        = "gs://staging-rahul-data-lake/staging"
    parameters = {
      input_subscription = "projects/rbn-development/subscriptions/staging-event-pipeline-queue"
      output_url         = "gs://staging-rahul-data-lake/"
      window_size_sec    = "60"
      file_prefix        = "staging"
      file_suffix        = ".json"
    }
    labels = {
      "env" = "dev"
    }
    transform_name_mappin        = ""
    max_workers                  = 2
    num_workers                  = 1
    on_delete                    = "drain"
    skip_wait_on_job_termination = true
    project                      = "rbn-development"
    region                       = "us-east4"
    service_account_email        = "dev-dataflow-sa@rbn-development.iam.gserviceaccount.com"
    network                      = "projects/rahul-management/global/networks/dev-main-vpc"
    subnetwork                   = "https://www.googleapis.com/compute/v1/projects/rahul-management/regions/us-east4/subnetworks/dev-mgmt-pvt-us-east4-subnet"
    machine_type                 = "n2-standard-2"
    ip_configuration             = "WORKER_IP_PRIVATE"
    additional_experiments       = ["streaming_mode_exactly_once"]
    enable_streaming_engine      = true
  },
}
