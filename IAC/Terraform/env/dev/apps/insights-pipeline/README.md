# Insights Pipeline Infrastructure (Dev Environment)

This directory contains the Terraform configuration for the insights pipeline infrastructure in the dev environment, including three Cloud Run Jobs and a shared artifact registry.

## Overview

The insights pipeline consists of three main components:

1. **insights-elt-pipeline-orchestrator** - Orchestrates the ELT pipeline workflow
2. **insights-raw-data-loader** - Loads raw data from various sources
3. **insights-dbt** - Transforms data using DBT

## Architecture

### Shared Artifact Registry
- **Name**: `dev-us-east4-insights-pipeline-gar`
- **Purpose**: Stores Docker images for all three insights pipeline services
- **Location**: `us-east4`
- **Format**: Docker

### Cloud Run Jobs

All three jobs are configured as Cloud Run Jobs with the following characteristics:

- **VPC Access**: Connected to the environment's main VPC for internal connectivity
- **Service Accounts**: Each job has its own service account with appropriate permissions
- **Secrets Management**: Uses Google Secret Manager for configuration
- **Resource Limits**: Configured based on expected workload

### Cloud Scheduler

The orchestrator job is automatically triggered by a Cloud Scheduler job:

- **Schedule**: Every 8 hours starting at midnight ET (`0 0,8,16 * * *`)
- **Timezone**: America/New_York
- **Target**: `dev-insights-elt-pipeline-orchestrator-us-east4-cr-job`
- **Authentication**: OAuth with dedicated service account

## Service Accounts and Permissions

### insights-elt-pipeline-orchestrator
- **Custom Role**: `insights_elt_pipeline_orchestrator_role`
- **Permissions**: Storage, BigQuery, Cloud SQL access
- **Purpose**: Orchestrates the entire pipeline workflow

### insights-raw-data-loader
- **Custom Role**: `insights_raw_data_loader_role`
- **Permissions**: Storage, BigQuery access
- **Purpose**: Loads raw data from external sources

### insights-dbt
- **Custom Role**: `insights_dbt_role`
- **Permissions**: Storage, BigQuery access
- **Purpose**: Transforms data using DBT models

## Deployment

### Prerequisites
1. Ensure you have the required secrets in Google Secret Manager:
   - `staging_insights-elt-pipeline-orchestrator`
   - `staging_insights-raw-data-loader`
   - `staging_insights-dbt`

2. Build and push Docker images to the artifact registry:
   ```bash
   docker build -t us-east4-docker.pkg.dev/rbn-development/dev-us-east4-insights-pipeline-gar/insights-elt-pipeline-orchestrator:latest .
   docker push us-east4-docker.pkg.dev/rbn-development/dev-us-east4-insights-pipeline-gar/insights-elt-pipeline-orchestrator:latest
   
   # Similar for other services...
   ```

### Deploy
```bash
cd IAC/Terraform/env/dev/apps/insights-pipeline
terraform init
terraform plan
terraform apply
```

## Image URLs

- **Artifact Registry**: `us-east4-docker.pkg.dev/rbn-development/dev-us-east4-insights-pipeline-gar`
- **Orchestrator**: `us-east4-docker.pkg.dev/rbn-development/dev-us-east4-insights-pipeline-gar/insights-elt-pipeline-orchestrator:latest`
- **Data Loader**: `us-east4-docker.pkg.dev/rbn-development/dev-us-east4-insights-pipeline-gar/insights-raw-data-loader:latest`
- **DBT**: `us-east4-docker.pkg.dev/rbn-development/dev-us-east4-insights-pipeline-gar/insights-dbt:latest`

## Resource Configuration

- **CPU**: 1-2 vCPU per job
- **Memory**: 1-2 GiB per job
- **Timeout**: 30-60 minutes per job

## Monitoring

All jobs include Datadog integration for monitoring and observability. The jobs are configured with appropriate health checks and logging.

## Security

- All jobs run with minimal required permissions
- Secrets are managed through Google Secret Manager
- VPC access is configured for internal network connectivity
- Service accounts follow the principle of least privilege
