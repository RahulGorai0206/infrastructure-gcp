# Terraform Module: Chronos HTTP Requester

## Description

This Terraform module deploys a serverless, scalable, and secure solution on Google Cloud Platform (GCP) for making periodic HTTP requests to services within a Virtual Private Cloud (VPC). It is designed as a modern, cloud-native replacement for cron jobs or Jenkins-based schedulers.

The module leverages a combination of managed GCP services for a robust and low-maintenance setup:
- **Cloud Run Jobs**: Executes the HTTP requests in a serverless, containerized environment.
- **Cloud Scheduler**: Triggers the Cloud Run jobs based on a standard cron schedule.
- **Secret Manager**: Securely stores and manages sensitive data like endpoint URLs, API keys, and request bodies.
- **Direct VPC Egress**: Enables Cloud Run jobs to communicate directly and efficiently with services on a private VPC network without requiring a separate VPC Access Connector.

The core logic uses a pre-built container image with `curl` and `jq`. Secrets are mounted as a JSON file, and a shell script dynamically unpacks the JSON keys into environment variables, constructs `curl` headers, and executes the HTTP request.

## Usage Example

Here is an example of how to use this module in an environment configuration (e.g., in `IAC/Terraform/env/dev/main.tf`):

```hcl
module "chronos_http_requester" {
  source                     = "../../modules/chronos-http-requester"

  project_id                 = "your-gcp-project-id"
  region                     = "us-east4"
  vpc_network_self_link      = "projects/your-gcp-project-id/global/networks/your-vpc-name"
  vpc_subnetwork_self_link   = "projects/your-gcp-project-id/regions/us-east4/subnetworks/your-subnet-name"
  deletion_protection        = false # Recommended to be 'true' for production

  configs = [
    {
      name        = "daily-report-service"
      schedule    = "0 2 * * *" # Every day at 2 AM
      time_zone   = "America/New_York"
      url         = "http://10.10.0.5/api/reports"
      method      = "POST"
      max_retries = 1 # Override the default number of retries for this job
      secret_path = "projects/your-gcp-project-id/secrets/daily-report-secret"
      secret_data = {
        # Sensitive headers and optional body go here
        "Content-Type" = "application/json"
        "x-api-key"    = "super-secret-api-key"
        body           = jsonencode({ "report_type" : "daily_summary" })
      }
    },
    {
      name        = "health-check-ping"
      schedule    = "*/15 * * * *" # Every 15 minutes
      url         = "http://internal-service.local/health"
      # method is optional, defaults to GET
      # max_retries is optional, defaults to 3
      secret_path = "projects/your-gcp-project-id/secrets/health-check-secret"
      # Omit `secret_data` to create an empty secret. The secret value must then be
      # added manually via the GCP console or a separate, secure process.
    }
  ]
}
```

## Inputs

| Name                       | Description                                                                                                                     | Type                                                                                             | Default | Required |
| -------------------------- | ------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------ | :-----: | :------: |
| `project_id`               | The GCP project ID where resources will be deployed.                                                                            | `string`                                                                                         |  n/a    |   yes    |
| `region`                   | The GCP region for resource deployment.                                                                                         | `string`                                                                                         |  n/a    |   yes    |
| `configs`                  | A list of objects, each defining a scheduled HTTP request. See structure below.                                                 | `list(object)`                                                                                   |  n/a    |   yes    |
| `vpc_network_self_link`    | The self-link of the VPC network to connect the Cloud Run jobs to (e.g., 'projects/my-project/global/networks/my-vpc').           | `string`                                                                                         |  n/a    |   yes    |
| `vpc_subnetwork_self_link` | The self-link of the VPC subnetwork to connect the Cloud Run jobs to (e.g., 'projects/my-project/regions/us-central1/subnetworks/my-subnet'). | `string`                                                                                         |  n/a    |   yes    |
| `deletion_protection`      | Whether to prevent the Cloud Run jobs from being accidentally destroyed. Should be set to `false` for test environments.          | `bool`                                                                                           | `true`  |    no    |

### `configs` Object Structure

Each object in the `configs` list must have the following attributes:

| Attribute       | Description                                                                                                                                                                                                                            | Type          | Required |
| --------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------- | :------: |
| `name`          | A unique name for the configuration (e.g., "daily-report"). Used to name the created resources.                                                                                                                                        | `string`      |   yes    |
| `schedule`      | The cron-formatted schedule for the job (e.g., "0 0 * * *").                                                                                                                                                                           | `string`      |   yes    |
| `url`           | The full URL endpoint to which the HTTP request will be sent.                                                                                                                                                                            | `string`      |   yes    |
| `secret_path`   | The full Secret Manager path for the secret (e.g., "projects/my-project/secrets/my-secret"). This secret should contain sensitive headers and an optional request body.                                                                | `string`      |   yes    |
| `method`        | The HTTP method to use (e.g., "POST", "PUT").                                                                                                                                                                                          | `string`      | no (GET) |
| `secret_data`   | A map of key-value pairs to be stored as the secret's value (version). If omitted, Terraform creates an empty secret, and you must add the secret value manually (e.g., via the GCP console or a secure pipeline). | `map(string)` |    no    |
| `time_zone`     | The time zone for the cron schedule (e.g., "America/New_York").                                                                                                                                                                        | `string`      | no (UTC) |
| `max_retries`   | The number of times the Cloud Run job will be retried on failure.                                                                                                                                                                      | `number`      |  no (3)  |

### Secret Data (`secret_data`) Workflow

The `secret_data` attribute is optional and controls how the secret's value (version) is managed.

- **When `secret_data` is provided**: Terraform will create a new version of the secret with the provided map as its JSON value. This is useful for managing non-critical secrets directly in code.
- **When `secret_data` is omitted (Recommended)**: Terraform will create the secret and add an initial version containing an empty JSON object (`{}`). This ensures that a `latest` version always exists for the Cloud Run job to mount successfully. You are then responsible for adding a *new* version with your sensitive value via the GCP Console, `gcloud` CLI, or a secure CI/CD pipeline. The new version will automatically become `latest`. This is the recommended approach for sensitive production credentials.

The JSON object stored in the secret can contain two types of keys:
- `body`: (Optional) The request body. For JSON, use `jsonencode()`.
- **All other keys**: These are automatically converted into HTTP headers. For example, a key `"Authorization"` with value `"Access-Token my-secret-token"` will be sent as the header `Authorization: Access-Token my-secret-token`.

> ⚠️ **Security Warning**: The values provided in `secret_data` are sensitive. While they are stored securely in Secret Manager, they may be visible in your Terraform plan files or logs. The `curl` command within the Cloud Run job is configured to run in silent mode (`-sf`) to prevent sensitive headers from being logged during execution. Always handle `secret_data` with care and avoid committing sensitive values directly to version control.

## Outputs

| Name              | Description                                                          |
| ----------------- | -------------------------------------------------------------------- |
| `job_names`       | A map of configuration names to the created Cloud Run job names.     |
| `scheduler_names` | A map of configuration names to the created Cloud Scheduler job names. |
| `secret_ids`      | A map of configuration names to the created Secret Manager secret IDs. |

## Testing a Job Manually

You can manually trigger a Cloud Run job for testing or debugging purposes using `gcloud`.

1.  **Find the job name**: Get the job name from the Terraform output `job_names` or by listing the jobs in your project.
2.  **Run the command**:

    ```sh
    gcloud run jobs execute [JOB_NAME] --region [REGION] --project [PROJECT_ID] --wait
    ```

    Replace `[JOB_NAME]`, `[REGION]`, and `[PROJECT_ID]` with your specific values. The `--wait` flag will stream logs from the execution to your terminal.