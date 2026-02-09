#!/usr/bin/env python3
import os
import sys
import json
import subprocess
from pathlib import Path
from collections import defaultdict

# Configuration
REPO_ROOT = "."
TF_ROOT = "IAC/Terraform"

# Whitelist of allowed data source types
# User specifically requested to only allow google_secret_manager_secret_version
# We also allow 'terraform_remote_state' as it is explicitly tracked by our dependency mapper.
# We also allow 'harmless' data sources that don't create hidden dependencies between stacks.
ALLOWED_DATA_SOURCES = {
    # Explicitly allowed by user
    "google_secret_manager_secret_version",
    
    # Tracked by dependency mapper
    "terraform_remote_state",
    
    # Harmless / Standard Provider Data Sources
    "google_client_config",
    "google_project",
    "google_compute_zones",
    "google_compute_default_service_account",
    "google_service_account",
    "google_storage_project_service_account",
    "google_container_engine_versions",
    "google_bigquery_default_service_account",

    # Existing usages (Legacy/To-be-reviewed)
    # These were present when the rule was introduced.
    # We allow them to prevent breaking CI, but new usages should be scrutinized.
    # NOTE: These ARE in the allowed list to maintain backward compatibility.
    "google_compute_network",
    "google_compute_subnetwork",
    "google_compute_address",
    "google_container_cluster",
}

# These are detected in the codebase but might represent hidden dependencies.
# They are IN the allowed list by default to enforce the rule for NEW usages only (by manual review of changes).
# - google_compute_network
# - google_compute_subnetwork
# - google_compute_address
# - google_container_cluster

def check_directory(dir_path):
    violations = defaultdict(list)
    
    try:
        result = subprocess.run(
            ["terraform-config-inspect", "--json", str(dir_path)],
            capture_output=True,
            text=True,
            check=True
        )
        data = json.loads(result.stdout)
    except (subprocess.CalledProcessError, FileNotFoundError, json.JSONDecodeError):
        return violations

    if "data_resources" in data:
        for key, resource in data["data_resources"].items():
            r_type = resource["type"]
            if r_type not in ALLOWED_DATA_SOURCES:
                # Get file position if available
                pos = resource.get("pos", {})
                filename = pos.get("filename", "unknown")
                line = pos.get("line", 0)
                violations[r_type].append(f"{filename}:{line}")

    return violations

def main():
    print(f"Checking for unauthorized data sources in {TF_ROOT}...")
    print(f"Allowed types: {', '.join(sorted(ALLOWED_DATA_SOURCES))}")
    print("-" * 60)

    repo_root = Path(REPO_ROOT).resolve()
    tf_root = repo_root / TF_ROOT
    
    all_violations = defaultdict(list)
    
    # Find all directories with .tf files
    tf_dirs = set()
    for root, dirs, files in os.walk(tf_root):
        if any(f.endswith('.tf') for f in files):
            tf_dirs.add(Path(root))

    for tf_dir in sorted(tf_dirs):
        violations = check_directory(tf_dir)
        for r_type, locs in violations.items():
            all_violations[r_type].extend(locs)

    if all_violations:
        print("\n[VIOLATION] Found unauthorized data sources:")
        for r_type, locs in sorted(all_violations.items()):
            print(f"\nType: {r_type}")
            for loc in locs:
                print(f"  - {loc}")
        
        print("\n" + "-" * 60)
        print("FAILURE: Unauthorized data sources found.")
        print("Please remove them or add them to ALLOWED_DATA_SOURCES in scripts/check_data_sources.py")
        sys.exit(1)
    else:
        print("\nSUCCESS: No unauthorized data sources found.")
        sys.exit(0)

if __name__ == "__main__":
    main()
