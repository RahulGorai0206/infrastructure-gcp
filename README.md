# Terraform Infrastructure as Code (IaC) Repository

This is central repository for all Google Cloud Platform infrastructure, managed via Terraform. This document serves as a technical guide for the deployment, management, and maintenance of the services defined herein.

## 1. Core Principles & Architecture

This repository adheres to a set of foundational infrastructure principles to ensure a robust, scalable, and secure environment.

* **Modularity & DRY Principle:** All infrastructure is defined as reusable **root modules** (`/modules`) that serve as standardized, versionable blueprints. These are consumed by **calling modules** (`/env`), which provide environment-specific parameters, adhering to the "Don't Repeat Yourself" principle.
* **Environment Segregation:** Infrastructure is deployed into distinct environments (`dev`, `prod-eu`, `prod-us`), each with its own dedicated Terraform state file to ensure complete isolation and prevent cross-environment contamination.
* **Hub-and-Spoke Network Model:** A **Host Project** contains the Shared VPC and core networking components (firewalls, subnets), acting as the hub. **Service Projects** are attached to this Shared VPC, allowing applications to consume network resources securely without managing them directly.
* **Configuration-Driven Infrastructure:** Deployments are primarily driven by variable maps defined in `terraform.tfvars` files. This allows for the dynamic creation of resources like IAM service accounts and custom roles without modifying the core HCL logic, promoting a GitOps-friendly workflow.

## 2. Directory Structure

The repository is organized into two main directories: `modules` (the HCL blueprints) and `env` (the environment-specific deployments).

```
IAC/Terraform
│ 
├── modules/            # Reusable "Root" Modules (The Blueprints)
│   ├── cloud-run/
│   ├── gke/
│   ├── iam/
│   ├── networking/
│   └── ...           # All other resource blueprints
│
└── env/                # Environment-Specific "Calling" Modules (The Deployments)
    ├── dev/
    │   ├── apps/
    │   │   └── action-service/ # A distinct Terraform state for this application
    │   ├── cloud-functions/
    │   │   └── audit-log-data-pipeline-stg-ingestion-function/
    │   ├── common/
    │   │   ├── iam/          # Manages shared IAM resources for 'dev'
    │   │   └── pub-sub/      # Manages shared Pub/Sub resources for 'dev'
    │   └── host/
    │       └── networking/   # Manages the Shared VPC and networking for 'dev'
    │
    ├── prod-eu/
    │   # ... (Structure is replicated for each environment)
    │
    └── prod-us/
        # ... (Structure is replicated for each environment)
```

### **`modules/` - Root Modules**

This directory contains the source-of-truth Terraform HCL code. Each subdirectory is a self-contained module defining a specific GCP resource (e.g., the `cloud-run` module contains the `google_cloud_run_v2_service` resource definition). **Modify these files only to introduce new features, fix bugs, or change the fundamental behavior of a resource type across all environments.**

### **`env/` - Calling Modules**

This is the operational directory for all deployments. Each subdirectory within an environment (e.g., `IAC/Terraform/env/dev/apps/action-service/`) represents a distinct Terraform workspace with its own state file. The `main.tf` files here are typically lightweight, consisting primarily of `module` blocks that call the root modules from the `/modules` directory, passing in environment-specific values from the local `terraform.tfvars` file.

## 3. Navigate and Modify Infrastructure

Follow these guides to locate and safely make changes. All Terraform commands should be run from within the specific deployment directory you are targeting.

### **How to Deploy or Modify a Microservice (`app`)**

1.  Navigate to the application's deployment directory:
    `IAC/Terraform/env/<environment>/apps/<application-name>/`
    *(Example: `IAC/Terraform/env/dev/apps/federation-workflow/`)*

2.  Modify the `terraform.tfvars` file. This is where you will manage image versions, environment variables, scaling parameters, and secret mounts.

3.  Follow the **Standard Deployment Workflow** below.

### **How to Deploy or Modify a Cloud Function**

The process is identical to a microservice, targeting a different directory:
`IAC/Terraform/env/<environment>/cloud-functions/<function-name>/`


### **How to Modify a Shared Common Resource (e.g., GKE, Pub/Sub)**

1.  Navigate to the common resource's directory:
    `IAC/Terraform/env/<environment>/common/<resource-type>/`
    *(Example: `IAC/Terraform/env/dev/common/gke/`)*

2.  Modify the `terraform.tfvars` file.

### **How to Modify Core Networking (Shared VPC, Firewalls)**

These are business-critical resources managed in the `host` configuration.

1.  Navigate to the relevant networking component's directory:
    `IAC/Terraform/env/<environment>/host/networking/<component-name>/`
    *(Example: `IAC/Terraform/env/dev/host/networking/firewall_rules/`)*

2.  Modify the `terraform.tfvars` file.

3.  **NOTE:** Changes to host networking can affect the connectivity and security of the entire environment. **These changes require rigorous peer review, a detailed rollout plan, and should only be performed during a maintenance window.**

## 4. Dev Setup

```
brew install terraform tflint
tflint --init
gcloud auth application-default login
```

## 5. Standard Deployment Workflow

Most developers can rely on the Github Actions workflows in this repo instead of running manually.

For any change, follow these steps from within the appropriate deployment directory.

1.  **Initialize Terraform:**
    ```bash
    terraform init
    ```

2.  **Validate and Format:**
    ```bash
    terraform fmt
    # below runs `terraform validate`, `tflint`, and custom checks
    $(git rev-parse --show-toplevel)/scripts/run_lint_suite.sh .
    ```

3.  **Plan Changes:**
    Generate a plan and save it to a file. This allows for review and ensures that what you apply is exactly what you planned.
    ```bash
    terraform plan -out=tfplan
    ```

4.  **Apply Changes:**
    Apply the saved plan. Do not apply without a plan file in production environments.
    ```bash
    terraform apply "tfplan"
    ```

## 6. State Management

Each deployment directory under `env/` manages its own remote state using a GCS backend, configured in `backend.tf`. This provides a centralized, versioned, and reliable source of truth for the infrastructure's state. State locking is enabled by default to prevent race conditions from concurrent `apply` operations.
