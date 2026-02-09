# Terraform Infrastructure as Code (IaC)

This repository contains Terraform modules and environment callers for provisioning Google Cloud Platform (GCP) infrastructure. It uses a modular caller/root pattern so environments can safely consume shared, versioned resource blueprints.

## Purpose

- Provide reusable Terraform modules for common GCP resources.
- Allow environment-specific deployments via caller modules under `IAC/Terraform/env/`.
- Enforce separation of concerns: modules = resource logic; env callers = environment configuration and remote state.

## Quick Links

- File: [IAC/Terraform](IAC/Terraform)
- Root modules: [IAC/Terraform/modules](IAC/Terraform/modules)
- Environments: [IAC/Terraform/env](IAC/Terraform/env)

## Repository Layout

IAC/Terraform
- modules/       # Reusable root modules (the blueprints)
- env/           # Environment-specific calling modules and deployments

Each module in `modules/` is intended to be generic and parameterized. Example modules present in this repo:

- artifact-registry
- cloud_storage
- cloud-dns
- cloud-run
- cloud-vpn
- cloudsql (with `mysql/` and `postgresql/` submodules)
- compute-engine (with `linux-vm`)
- gke
- iam (contains `custom-role`, `helper`, `member-iam`, `service-account-new`)
- networking (contains `cloud_dns`, `firewall`, `nat_gateway`, `private_service_access`, `subnets`, `vpc`)

Example environment layout (under `IAC/Terraform/env/`):

- `<environment>/common/` — shared resources for the environment (e.g., `artifact-registry`, `cloudsql`, `gke`, `iam`, `gcs`, `cloud-run`, `compute-engine`, `networking`, `cloud_vpn`).
- `<environment>/host/` — host project resources that manage Shared VPC and core networking for the environment.
- `<environment>/apps/` — per-application deployment directories (each with its own state/workspace).

## Core Principles

- Modularity: keep resource logic in `modules/` and environment wiring in `env/`.
- Environment isolation: each deployment directory under `env/` manages its own Terraform state.
- Configuration-driven: use `terraform.tfvars` files in caller directories to supply environment values.

## Dev Setup (cross-platform)

Install Terraform, `tflint`, and the Google Cloud SDK for your platform, then authenticate.

- macOS (Homebrew):
```bash
brew install terraform tflint google-cloud-sdk
tflint --init
gcloud auth application-default login
```

- Windows (PowerShell, Chocolatey):
```powershell
choco install terraform tflint google-cloud-sdk
tflint --init
gcloud auth application-default login
```

- Linux / Manual: follow the official installation guides for Terraform, `tflint`, and the Google Cloud SDK. After installing:
```bash
tflint --init
gcloud auth application-default login
```

## Standard Deployment Workflow

Run these commands from the specific deployment directory under `IAC/Terraform/env/<environment>/...`.

1. Initialize:
```bash
terraform init
```
2. Format & validate (also run linting):
```bash
terraform fmt
$(git rev-parse --show-toplevel)/scripts/run_lint_suite.sh .
```
3. Plan:
```bash
terraform plan -out=tfplan
```
4. Apply:
```bash
terraform apply "tfplan"
```

## State Management

Each deployment directory uses a remote GCS backend (configured in `backend.tf`) so Terraform state is centralized and locks are enabled to prevent concurrent `apply` operations.

## Conventions

- Keep modules parameterized and side-effect free where possible.
- Environment callers should only set variables and provide backend configuration, not change module internals.
- Use `terraform.tfvars` files for environment-specific parameters.

## Validation & Linting

- `terraform fmt` — ensure HCL formatting.
- `terraform validate` — checks configuration syntax and basic provider requirements.
- `tflint` — provider-specific linting rules (initialized with `tflint --init`).
- `scripts/run_lint_suite.sh` — repository helper that runs multiple checks.

## Adding Modules or Environments

1. Add or update a module in `IAC/Terraform/modules/` and keep inputs/outputs stable where possible.
2. Add a caller under `IAC/Terraform/env/<environment>/` that references the module and provides `terraform.tfvars`.
3. Run format, linting and a plan in the new caller directory.

## Useful Files

- `IAC/Terraform/modules/*` — module sources.
- `IAC/Terraform/env/*` — environment callers and deployment directories.
- `scripts/run_lint_suite.sh` — linting helper (repo root).

## Contribution

Create a PR with a clear description, include a plan/apply run where applicable (or a preview plan), and request review for networking or host changes.

## Support / Contacts

Open an issue or ping the infrastructure team in your org's Slack channel for questions about module usage, backend configuration, or deployment policies.

---
Generated to match repository structure and workflows. If you want additional sections (examples, diagram, or ownership info), tell me what to include.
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
    
### **`modules/` - Root Modules**

This directory contains the source-of-truth Terraform HCL code. Each subdirectory is a self-contained module defining a specific GCP resource (e.g., the `cloud-run` module contains the `google_cloud_run_v2_service` resource definition). **Modify these files only to introduce new features, fix bugs, or change the fundamental behavior of a resource type across all environments.**

Common modules present in this repository (examples):
- `artifact-registry`
- `cloud_storage`
- `cloud-dns`
- `cloud-run`
- `cloud-vpn`
- `cloudsql` (contains `mysql/` and `postgresql/` submodules)
- `compute-engine` (contains `linux-vm`)
- `gke`
- `iam` (contains `custom-role`, `helper`, `member-iam`, `service-account-new`)
- `networking` (contains `cloud_dns`, `firewall`, `nat_gateway`, `private_service_access`, `subnets`, `vpc`)

If you add or change modules, keep them generic and parameterized so environment callers under `env/` can consume them without local edits.

**Repository Terraform Layout**

The repository follows a clear caller/root pattern:
- `env/` — environment-specific calling modules and deployments. Each environment (for example `prod-us`) contains directories like `common/` and `host/` and further subfolders for resources (e.g., `artifact-registry`, `gke`, `iam`, `networking`). Each deployment directory is intended to be a separate Terraform workspace with its own remote state (see State Management).
- `modules/` — reusable root modules (the blueprints) consumed by `env/` callers.

Example environment layout (found under `IAC/Terraform/env/`):
- `prod-us/common/` — shared resources for the environment (e.g., `artifact-registry`, `cloudsql`, `gke`, `iam`, `gcs`, `cloud-run`, `compute-engine`, `networking`, `cloud_vpn`).
- `env/<environment>/host/` — host project resources that manage Shared VPC and core networking for the environment.

This structure enforces separation of concerns: root modules contain resource logic while `env/` callers define environment-specific variables and remote state configuration.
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

Install the developer tools for your platform. Examples below — pick the method that fits your system.

- macOS (Homebrew):
```
brew install terraform tflint google-cloud-sdk
tflint --init
gcloud auth application-default login
```

- Windows (PowerShell, Chocolatey):
```
choco install terraform tflint google-cloud-sdk
tflint --init
gcloud auth application-default login
```

- Manual / Other platforms: follow the official install guides for Terraform, tflint, and the Google Cloud SDK. After installing, run:
```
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
