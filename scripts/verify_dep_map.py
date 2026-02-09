#!/usr/bin/env python3
import os
import sys
import json
import subprocess
from pathlib import Path

# Configuration
REPO_ROOT = "."
SCRIPT_PATH = "scripts/tf_dep_map.py"

def run_tool(files, output_format="json"):
    """Runs the tf_dep_map.py tool and returns the output."""
    cmd = ["python3", SCRIPT_PATH, "--files"] + files + ["--output", output_format]
    try:
        result = subprocess.run(cmd, capture_output=True, text=True, check=True)
        return json.loads(result.stdout)
    except subprocess.CalledProcessError as e:
        print(f"Error running tool: {e.stderr}")
        return None
    except json.JSONDecodeError as e:
        print(f"Error decoding JSON: {e}")
        print(f"Output was: {result.stdout}")
        return None

def verify_scenario(name, changed_files, expected_partials, unexpected_partials=None):
    """
    Verifies a test scenario.
    - name: Name of the test case.
    - changed_files: List of files to simulate as changed.
    - expected_partials: List of strings that MUST be present in the output paths.
    - unexpected_partials: List of strings that MUST NOT be present.
    """
    print(f"Running Test: {name}")
    output = run_tool(changed_files)
    
    if output is None:
        print("  [FAIL] Tool execution failed.")
        return False

    # Flatten output to just paths if it's a list of strings, or extract 'dir' if it's a matrix
    # The tool outputs a list of strings by default (runnable targets)
    # If output is matrix, it's a list of dicts.
    
    # We are using default output which is list of strings (runnable targets)
    # But wait, the tool filters runnable targets to be in IAC/Terraform/env/
    
    passed = True
    output_set = set(output)
    
    # Check expected
    for expected in expected_partials:
        found = False
        for path in output_set:
            if expected in path:
                found = True
                break
        if not found:
            print(f"  [FAIL] Expected path containing '{expected}' not found.")
            passed = False
    
    # Check unexpected
    if unexpected_partials:
        for unexpected in unexpected_partials:
            for path in output_set:
                if unexpected in path:
                    print(f"  [FAIL] Unexpected path containing '{unexpected}' found: {path}")
                    passed = False

    if passed:
        print("  [PASS]")
    return passed

def main():
    print("Starting Verification Suite...")
    
    # Scenario 1: Core Module Change
    # Changing external_https_lb should affect many apps
    verify_scenario(
        "Core Module Change (external_https_lb)",
        ["IAC/Terraform/modules/networking/loadbalancer/external_https_lb/main.tf"],
        ["IAC/Terraform/env/dev/apps/api", "IAC/Terraform/env/dev/apps/tickets-ui"]
    )

    # Scenario 2: Remote State Producer Change
    # Changing MySQL should affect CloudSQL DNS config which reads its state
    verify_scenario(
        "Remote State Dependency (MySQL -> DNS)",
        ["IAC/Terraform/env/dev/common/cloudsql/mysql/main.tf"],
        ["IAC/Terraform/env/dev/common/cloudsql/cloudsql-cloudflare-dns"]
    )

    # Scenario 3: Leaf Node Change
    # Changing an app should only affect itself (unless something depends on it, which is rare for apps)
    verify_scenario(
        "Leaf Node Change (API App)",
        ["IAC/Terraform/env/dev/apps/api/ext-alb.tf"],
        ["IAC/Terraform/env/dev/apps/api"],
        unexpected_partials=["IAC/Terraform/env/dev/apps/tickets-ui"] # Should not affect other apps
    )

    # Scenario 4: Variable Change affecting Remote State
    # Changing tfvars in DNS config (though this is a consumer, let's see if it detects itself)
    # Actually, if we change tfvars, the module itself is changed.
    verify_scenario(
        "TFVars Change",
        ["IAC/Terraform/env/dev/common/cloudsql/cloudsql-cloudflare-dns/terraform.tfvars"],
        ["IAC/Terraform/env/dev/common/cloudsql/cloudsql-cloudflare-dns"]
    )
    
    # Scenario 5: Shared Module (GKE)
    # Changing GKE module should affect dev and prod GKE envs
    verify_scenario(
        "Shared Module Change (GKE)",
        ["IAC/Terraform/modules/gke/main.tf"],
        ["IAC/Terraform/env/dev/common/gke", "IAC/Terraform/env/prod-us/common/gke"]
    )

if __name__ == "__main__":
    main()
