# Terraform Secret Version Updater

This script automates the process of updating secret versions in Terraform `.tfvars` files. It scans a specified environment, finds all secrets managed by Google Cloud Secret Manager, and updates their version numbers to the latest available (and enabled) version.

## Prerequisites
Before running this script, ensure you have the following installed and configured:
1. gcloud CLI: The Google Cloud command-line tool. You must be authenticated with credentials that have permission to list secret versions (e.g., secretmanager.versions.list).
2. perl: The Perl programming language, used for in-place file editing with complex regular expressions.
3. A specific directory structure: The script is designed to work with a repository that follows a predefined layout.

## Expected Directory Structure
The script navigates from its own location to find the Terraform environment files. It expects the following structure:
```Bash 
.
├── IAC/
│   └── Terraform/
│       └── env/
│           ├── dev/
│           │   ├── apps/
│           │   │   ├── my-app-1/
│           │   │   │   └── terraform.tfvars
│           │   │   └── ...
│           │   └── cloud-functions/
│           │       ├── my-func-1/
│           │       │   └── terraform.tfvars
│           │       └── ...
│           └── prod/
│               └── ...
└── scripts/  <-- Place this script here
    └── secret_ver_update.sh
```

## Usage

- Make the script executable.

    ```Bash
    chmod +x scripts/secret_ver_update.sh
    ```

- Run the script.
    ```Bash
    .scripts/secret_ver_update.sh
    ```

- Select an environment. The script will automatically detect and list the available environments from the `IAC/Terraform/env/` directory. Enter the number corresponding to the environment you want to update.

    ```Bash
    $ .scripts/secret_ver_update.sh
        Available Environments:
        1) dev
        2) prod
        3) staging
        Please select an environment number: 3
    ```
- Review the output. The script will scan the apps and cloud-functions directories for the selected environment. It will print its progress, indicating which secrets are being updated. The `terraform.tfvars` files are modified in-place.
Example Output:
    ```Bash
    Targeting Environment: prod-eu
    Path: /path/to/project/IAC/Terraform/env/dev

    === STARTING APPS DIRECTORY SCAN ===
    ------------------------------------------------------------
    [PROCESSING APP] Folder: my-app-1 | File: .../my-app-1/terraform.tfvars
    * (P1) Updating my-secret-name: "12" -> "14"
    * (P3) Updating another-secret: "5" -> "6"
    ------------------------------------------------------------
    [PROCESSING APP] Folder: my-app-2 | File: .../my-app-2/terraform.tfvars
    - All up to date.

    === STARTING CLOUD-FUNCTIONS DIRECTORY SCAN ===
    ------------------------------------------------------------
    [PROCESSING FUNCTION] Folder: my-func-1 | File: .../my-func-1/terraform.tfvars
    * Updating some-function-secret: "3" -> "4"
    ------------------------------------------------------------
    Update process finished.
    ```
    </br>
### How It Works
- The script prompts the user to select a target environment (dev, prod, etc.). 
- It finds all `terraform.tfvars` files within the apps and cloud-functions subdirectories of that environment.
- For each file, it uses perl regular expressions to parse out secret names and their current versions. It handles different structures commonly found in Cloud Run, Cloud Run Jobs and Cloud Functions Terraform configurations.
- It uses the gcloud secrets versions list command to fetch the latest enabled version for each discovered secret.
- If the version in the file is outdated, the script uses perl to perform an in-place replacement with the new version number.
- A temporary cache file is used during a single run to avoid redundant gcloud calls for the same secret. This file is automatically deleted when the script finishes.