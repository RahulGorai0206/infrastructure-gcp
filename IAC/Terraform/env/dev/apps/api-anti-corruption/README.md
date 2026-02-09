# Terraform Deployment: api-anti-corruption

This repository contains the complete Terraform configuration for deploying the **api-anti-corruption** application and its supporting infrastructure on Google Cloud Platform (GCP).

## 1. Overview

This configuration automates the provisioning of a secure, scalable, and serverless application environment. It utilizes a modular Terraform structure with remote state management via Google Cloud Storage to ensure consistency and facilitate team collaboration.

The core infrastructure consists of a containerized application deployed on **Cloud Run**, fronted by a **Google Cloud Regional Load Balancer**. DNS is managed via **Cloudflare**, which points to the load balancer's public IP address.

## 2. High-Level Architecture

The architecture follows a Shared VPC for centralized network management and a dedicated service project for application resources.

**Project Structure:**

* **Host Project (`rahul-management`):** Contains shared network resources, including the VPC, subnets, and the Load Balancer frontend.
* **Service Project (`rbn-development`):** Contains all application-specific resources, such as Cloud Run, Artifact Registry, and IAM service accounts.

## 3. Prerequisites

* **Terraform CLI:** Version `1.12.x` or later.
* **Google Cloud SDK (`gcloud`):** Authenticated with User Account (`gcloud auth login`, `export GOOGLE_OAUTH_ACCESS_TOKEN=$(gcloud auth print-access-token)`).
* **Permissions:** The principal executing Terraform must have permissions to manage all resources defined in the configuration in both the host and service projects.
* **Terraform Backend:** A GCS bucket for the remote state must exist and be configured in `backend.tf`.
* **Secrets:** All required secrets (DB Credentials, application credentials, URLs) must be pre-populated in Google Secret Manager.
* **Docker Image:** The application's container image must be built and pushed to the target Artifact Registry repository specified in `terraform.tfvars`.

## 4. Folder Structure

The configuration is organized by resource type for clarity and maintainability.

```
api-anti-corruption/
├── artifact_registry.tf         # Manages the Artifact Registry repository
├── backend.tf                   # Configures the Terraform remote state backend
├── cloud_run.tf                 # Defines the Cloud Run service, sidecars, and volumes
├── cloudflare_dns.tf            # Manages the Cloudflare DNS A record
├── iam.tf                       # Manages the Service Account, Custom Role, and bindings
├── int_certificate_manager.tf   # Manages the Google-managed SSL Certificate
├── int-alb.tf                   # Defines the Internal/External Load Balancer
├── outputs.tf                   # Declares stack output variables
├── providers.tf                 # Configures Terraform providers (Google Cloud, Cloudflare)
├── serverless_neg.tf            # Defines the Serverless NEG for the Cloud Run service
├── terraform.tfvars             # Contains all user-configurable variables for this environment
└── variables.tf                 # Defines all input variables and their types
```

## 5. Configuration

All environment-specific variables are defined in `terraform.tfvars`. This file is the primary interface for customizing a deployment. The `iam.tf` file uses a `for_each` loop over the `service_account_configs` map to dynamically generate service accounts and custom roles, allowing for flexible IAM management directly from the variables file.

## 6. Deployment Steps

1.  **Initialize Terraform:**
    Navigate to the application directory and run `init`. This downloads the provider plugins and configures the backend.
    ```bash
    terraform init
    ```

2.  **Format and Validate:**
    Ensure code is correctly formatted and the configuration is syntactically valid.
    ```bash
    terraform fmt
    terraform validate
    ```

3.  **Plan the Deployment:**
    Run `plan` to generate an execution plan. **Critically review this plan** to ensure it reflects the intended changes.
    ```bash
    terraform plan
    ```

4.  **Apply the Configuration:**
    If the plan is acceptable, apply the changes to provision the infrastructure.
    ```bash
    terraform apply
    ```

## 7. Key Resources Provisioned

* **Artifact Registry:** A Docker repository configured with immutable tags to prevent accidental overwrites of release artifacts.
* **IAM:**
    * **Service Account:** A dedicated SA is created per application, following the principle of least privilege.
    * **Custom Role:** A custom role is generated from a list of permissions defined in `terraform.tfvars`, ensuring the SA has only the access it needs.
* **Cloud Run Service:**
    * **Secrets:** Secrets from Secret Manager are mounted as **volumes**. The `volumes` block is defined at the service level, and the `volume_mounts` block within each container specifies the mount path. This allows for secure, granular secret injection per container (including sidecars).
    * **VPC Access:** The `vpc_access` block configures the service to route egress traffic through a Serverless VPC Access Connector, enabling private communication with resources like Cloud SQL and Memorystore on the Shared VPC.
* **Networking Stack:**
    * **Google Managed Certificate:** A regional certificate is provisioned and attached to the load balancer's target proxy. Google handles its lifecycle and renewal.
    * **Load Balancer:** A regional External or Internal HTTPS Load Balancer is created with a forwarding rule, a target proxy, and a URL map.
    * **Serverless NEG:** Acts as the backend for the load balancer, dynamically routing traffic to healthy Cloud Run instances.
* **Cloudflare DNS:** An `A` record is created in the specified Cloudflare zone, pointing the application's domain to the load balancer's static IP address.

## 8. State Management

This project uses a GCS bucket for remote state storage, configured in `backend.tf`. This provides a centralized, reliable source of truth for the infrastructure's state and enables state locking to prevent concurrent modifications.

## 9. Outputs

After a successful deployment, key information can be retrieved from the outputs.

```bash
# Example: Get the IP address of the load balancer
terraform output load_balancer_ip
```
