#!/bin/bash
#
# This script recursively finds all Terraform projects (identified by a
# backend.tf file) and checks for state locks. If a lock is found, it
# prompts the user to force-unlock it.
#
# Flags:
#   -y, --yes: Automatically unlock all locked projects without prompting.

set -eo pipefail

# --- Configuration ---
# Set to "true" to automatically answer "yes" to all unlock prompts.
AUTO_UNLOCK=false
TERRAFORM_COMMAND="terraform"

# --- Argument Parsing ---
for arg in "$@"; do
  case $arg in
    -y|--yes)
      AUTO_UNLOCK=true
      shift
      ;;
  esac
done

# --- Main Logic ---
main() {
  # Exit gracefully on Ctrl+C.
  # This ensures that the script stops processing further directories.
  trap "echo -e '\n\nInterrupted by user. Exiting...' >&2; exit 130" INT

  local start_dir
  start_dir=$(pwd)
  local log_file="${start_dir}/unlock_errors.log"

  # Clear the log file at the beginning of the run
  > "${log_file}"

  echo "Starting scan for Terraform locks in $start_dir"
  echo "Errors will be logged to: ${log_file}"

  # Find all backend.tf files and store them in an array. This is a robust
  # way to handle file paths and avoids stdin redirection issues with the
  # interactive prompt in the loop.
  local backend_files=()
  while IFS= read -r -d $'\0' file; do
      backend_files+=("$file")
  done < <(find . -type f -name "backend.tf" -print0)

  # Loop through each found terraform project.
  for backend_file in "${backend_files[@]}"; do
    local project_dir
    project_dir=$(dirname "${backend_file}")
    
    # Run each directory check in a subshell to isolate environments
    # and prevent `cd` from affecting the main script.
    (
      cd "${project_dir}"
      local project_path
      project_path=$(pwd)
      echo "--------------------------------------------------"
      echo "Checking: ${project_path}"

      # 1. Initialize Terraform
      echo "Running 'terraform init'..."
      if ! ${TERRAFORM_COMMAND} init -input=false -no-color >/dev/null 2>>"${log_file}"; then
        echo " [ERROR] 'terraform init' failed in ${project_path}. See ${log_file} for details."
        # Append extra context to the log file
        echo "--- Error in ${project_path} at $(date) ---" >> "${log_file}"
        return
      fi

      # 2. Check for a lock by running 'terraform plan'
      echo "Running 'terraform plan' to check for lock..."
      local plan_output
      plan_output=$(${TERRAFORM_COMMAND} plan -input=false -no-color 2>&1) || true

      # 3. Analyze output for lock information
      if [[ ! "$plan_output" =~ "Error acquiring the state lock" ]]; then
        echo " [INFO] No state lock found."
        return
      fi

      local lock_id
      lock_id=$(echo "$plan_output" | sed -n 's/.*ID: *//p')

      if [[ -z "$lock_id" ]]; then
        echo " [ERROR] Lock detected, but could not parse Lock ID. Full output:"
        echo "$plan_output"
        return
      fi

      echo " [LOCK FOUND] Lock ID: ${lock_id}"

      # 4. Prompt for unlock or proceed if -y is passed
      local proceed=false
      if [[ "$AUTO_UNLOCK" == "true" ]]; then
        proceed=true
      else
        read -r -p " > Do you want to force-unlock this state? (y/N): " response
        if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
          proceed=true
        fi
      fi

      # 5. Execute force-unlock
      if [[ "$proceed" == "true" ]]; then
        echo " > Attempting to force-unlock..."
        if ${TERRAFORM_COMMAND} force-unlock -force "${lock_id}"; then
          echo " [SUCCESS] Successfully force-unlocked."
        else
          echo " [ERROR] 'terraform force-unlock' failed. The lock may have been released by another process, or you may lack permissions."
        fi
      else
        echo " > Skipping unlock."
      fi
    )
  done
  
  echo "--------------------------------------------------"
  echo "Scan complete."
}

# --- Execution ---
main "$@"

