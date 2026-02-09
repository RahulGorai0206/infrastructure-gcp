# 1Password SCIM Bridge on Cloud Run

Terraform configuration to deploy the 1Password SCIM Bridge on Google Cloud Run.

## Prerequisites

1. 1Password Business account with administrative privileges
2. GCP project with billing enabled
3. Secret `1password_scimsession` in Secret Manager containing the scimsession file content

## Setup

### Create Secret

```bash
gcloud secrets create 1password_scimsession \
  --data-file=~/Downloads/scimsession \
  --project=rbn-development
```

## Deployment

```bash
cd IAC/Terraform/env/dev/apps/1password-scim
terraform init
terraform plan
terraform apply
```

## Configuration

- **Service**: `1password-scim`
- **Location**: `us-east4`
- **Image**: `1password/scim:v2.9.13`
- **Port**: `3002`
- **Scaling**: 1 instance (min/max)
- **Authentication**: scimsession file mounted at `/home/opuser/.op/scimsession`

## Post-Deployment

1. Get the service URI from Terraform outputs
2. Configure your identity provider to use the Cloud Run service URL as the SCIM endpoint
3. Connect the SCIM bridge to your 1Password account

## References

- [1Password SCIM Examples - Google Cloud Run](https://github.com/1Password/scim-examples/tree/main/google-cloud-run)
- [1Password SCIM Examples](https://github.com/1Password/scim-examples)
- [1Password SCIM Deployment Guide for GCP](https://support.1password.com/scim-deploy-gcp/)
