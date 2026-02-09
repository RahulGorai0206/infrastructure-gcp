#!/bin/bash

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

REPO_BASE_PATH="${SCRIPT_DIR}/../IAC/Terraform/env"
if [ ! -d "$REPO_BASE_PATH" ]; then
    echo -e "${RED}Error: Base directory not found: $REPO_BASE_PATH${NC}"
    echo "Current Script Location: $SCRIPT_DIR"
    exit 1
fi
AVAILABLE_ENVS=()
while IFS= read -r line; do
    AVAILABLE_ENVS+=("$line")
done < <(ls -1 "$REPO_BASE_PATH")

if [ ${#AVAILABLE_ENVS[@]} -eq 0 ]; then
    echo -e "${RED}Error: No environment directories found in $REPO_BASE_PATH${NC}"
    exit 1
fi

echo -e "${BLUE}Available Environments:${NC}"
PS3="Please select an environment number: "

select TARGET_ENV in "${AVAILABLE_ENVS[@]}"; do
    if [[ -n "$TARGET_ENV" ]]; then
        break
    else
        echo -e "${RED}Invalid selection. Please try again.${NC}"
    fi
done

echo ""
ENV_PATH="${REPO_BASE_PATH}/${TARGET_ENV}"
echo -e "${GREEN}Targeting Environment: $TARGET_ENV${NC}"
echo "Path: $ENV_PATH"

# Set Directories
APPS_DIR="${ENV_PATH}/apps"
FUNCTIONS_DIR="${ENV_PATH}/cloud-functions"
FILE_NAME="terraform.tfvars"

if ! command -v gcloud &> /dev/null; then echo "Error: gcloud is not installed."; exit 1; fi
if ! command -v perl &> /dev/null; then echo "Error: perl is not installed."; exit 1; fi

CACHE_FILE=$(mktemp /tmp/secret_cache.XXXXXX)
trap 'rm -f "$CACHE_FILE"' EXIT

print_separator() {
    printf '%*s\n' "${COLUMNS:-60}" '' | tr ' ' -
}
get_gcp_version() {
    local proj=$1
    local sec=$2
    local key="${proj}|${sec}"
    
    local cached_val
    cached_val=$(grep -F "^${key}=" "$CACHE_FILE" | cut -d'=' -f2)

    if [[ -n "$cached_val" ]]; then
        echo "$cached_val"
        return
    fi
    # Fetch from Google
    local val
    val=$(gcloud secrets versions list "$sec" \
        --project="$proj" \
        --filter="state:enabled" \
        --limit=1 \
        --sort-by="~createTime" \
        --format="value(name)" 2>/dev/null | awk -F'/' '{print $NF}')
    
    if [[ -z "$val" ]]; then
        val="MISSING"
    fi

    echo "${key}=${val}" >> "$CACHE_FILE"
    echo "$val"
}

# ==============================================================================
# FUNCTION 1: Process 'apps'
# ==============================================================================
process_apps() {
    echo ""
    echo -e "${BLUE}=== STARTING APPS DIRECTORY SCAN ===${NC}"
    if [ ! -d "$APPS_DIR" ]; then 
        echo -e "${YELLOW}Directory $APPS_DIR not found. Skipping apps scan.${NC}"
        return
    fi

    while IFS= read -r file; do
        print_separator
        folder_name=$(basename "$(dirname "$file")")
        echo "[PROCESSING APP] Folder: $folder_name | File: $file"
        file_updated=false
        project_id=$(perl -lne 'print $1 if /service_project_id\s*=\s*"([^"]+)"/' "$file" | head -n 1)

        if [[ -z "$project_id" ]]; then
            echo "  [SKIP] No 'service_project_id' found in file."
            continue
        fi

        # ---------------------------------------------------------
        # PASS 1: Cloud Run Secrets from Volumes
        # ---------------------------------------------------------
        secrets_std=$(perl -lne 'print $1 if /secret\s*=\s*"([^"]+)"/' "$file")

        for secret_name in $secrets_std; do
            current_version=$(perl -0777 -ne "print \$1 if /secret\s*=\s*\"$secret_name\".*?version\s*=\s*\"([^\"]+)\"/s" "$file")

            if [[ -z "$current_version" ]]; then continue; fi
            if [[ "$current_version" == *"|"* ]]; then continue; fi 
            latest_version=$(get_gcp_version "$project_id" "$secret_name")

            if [[ -z "$latest_version" ]] || [[ "$latest_version" == "MISSING" ]]; then continue; fi
            if [[ "$current_version" != "$latest_version" ]]; then
                echo -e "${GREEN}  * (P1) Updating $secret_name: \"$current_version\" -> \"$latest_version\"${NC}"
                perl -i -0777 -pe "s/(secret\s*=\s*\"\Q$secret_name\E\".*?version\s*=\s*\")[^\"]+(\")/\${1}$latest_version\${2}/s" "$file"
                file_updated=true
            fi
        done

        # ---------------------------------------------------------
        # PASS 2: CLOUD RUN JOBS Secrets
        # ---------------------------------------------------------
        raw_matches_p2=$(perl -0777 -ne 'while (/secret_name\s*=\s*"([^"]+)"(?:(?!secret_name)[\s\S])*?items\s*=\s*\[(?:(?!secret_name)[\s\S])*?version\s*=\s*"([^"]+)"/g) { print "$1|$2\n" }' "$file")
        
        while IFS='|' read -r secret_name current_version; do
            if [[ -z "$secret_name" ]] || [[ -z "$current_version" ]]; then continue; fi
            if [[ "$current_version" == *"|"* ]]; then continue; fi
            latest_version=$(get_gcp_version "$project_id" "$secret_name")

            if [[ -z "$latest_version" ]] || [[ "$latest_version" == "MISSING" ]]; then
                echo -e "${YELLOW}  ! Warning: Found '$secret_name' (v$current_version) but GCP fetch failed. Skipping.${NC}"
                continue
            fi
            if [[ "$current_version" != "$latest_version" ]]; then
                echo -e "${GREEN}  * (P2) Updating $secret_name: \"$current_version\" -> \"$latest_version\"${NC}"
                perl -i -0777 -pe "s/(secret_name\s*=\s*\"\Q$secret_name\E\"(?:(?!secret_name)[\s\S])*?items\s*=\s*\[(?:(?!secret_name)[\s\S])*?version\s*=\s*\")[^\"]+(\")/\${1}$latest_version\${2}/g" "$file"
                file_updated=true
            fi
        done <<< "$raw_matches_p2"

        # ---------------------------------------------------------
        # PASS 3: ENV VARIABLES & GENERIC BLOCKS
        # ---------------------------------------------------------
        raw_matches_p3=$(perl -0777 -ne 'while (/secret\s*=\s*"([^"]+)"(?:(?!secret\s*=)[\s\S])*?version\s*=\s*"([^"]+)"/g) { print "$1|$2\n" }' "$file")

        while IFS='|' read -r secret_name current_version; do
            if [[ -z "$secret_name" ]] || [[ -z "$current_version" ]]; then continue; fi
            if [[ "$current_version" == *"|"* ]]; then continue; fi
            latest_version=$(get_gcp_version "$project_id" "$secret_name")

            if [[ -z "$latest_version" ]] || [[ "$latest_version" == "MISSING" ]]; then
                echo -e "${YELLOW}  ! Warning: Found '$secret_name' (v$current_version) but GCP fetch failed. Skipping.${NC}"
                continue
            fi
            if [[ "$current_version" != "$latest_version" ]]; then
                echo -e "${GREEN}  * (P3) Updating $secret_name: \"$current_version\" -> \"$latest_version\"${NC}"
                perl -i -0777 -pe "s/(secret\s*=\s*\"\Q$secret_name\E\"(?:(?!secret\s*=)[\s\S])*?version\s*=\s*\")[^\"]+(\")/\${1}$latest_version\${2}/g" "$file"
                file_updated=true
            fi
        done <<< "$raw_matches_p3"

        if [ "$file_updated" = false ]; then echo "  - All up to date."; fi
    done < <(find "$APPS_DIR" -type f -name "$FILE_NAME" | sort)
}

# ==============================================================================
# FUNCTION 2: Process 'cloud-functions'
# ==============================================================================
process_cloud_functions() {
    echo ""
    echo -e "${BLUE}=== STARTING CLOUD-FUNCTIONS DIRECTORY SCAN ===${NC}"
    if [ ! -d "$FUNCTIONS_DIR" ]; then 
        echo -e "${YELLOW}Directory $FUNCTIONS_DIR not found. Skipping functions scan.${NC}"
        return
    fi

    while IFS= read -r file; do
        print_separator
        folder_name=$(basename "$(dirname "$file")")
        echo "[PROCESSING FUNCTION] Folder: $folder_name | File: $file"
        file_updated=false
        # Matches projects/PID/secrets/NAME/versions/VERSION
        matches=$(perl -lne 'print "$1|$2|$3" if /projects\/([^\/]+)\/secrets\/([^\/]+)\/versions\/([^\"]+)/' "$file")

        for match in $matches; do
            IFS='|' read -r f_project_id f_secret_name f_current_version <<< "$match"
            latest_version=$(get_gcp_version "$f_project_id" "$f_secret_name")

            if [[ -z "$latest_version" ]] || [[ "$latest_version" == "MISSING" ]]; then
                echo -e "${YELLOW}  ! Warning: Found '$f_secret_name' but GCP fetch failed. Skipping.${NC}"
                continue
            fi
            if [[ "$f_current_version" != "$latest_version" ]]; then
                echo -e "${GREEN}  * Updating $f_secret_name: \"$f_current_version\" -> \"$latest_version\"${NC}"
                
                old_path="projects/$f_project_id/secrets/$f_secret_name/versions/$f_current_version"
                new_path="projects/$f_project_id/secrets/$f_secret_name/versions/$latest_version"
                
                perl -i -pe "s|\Q$old_path\E|$new_path|g" "$file"
                file_updated=true
            fi
        done

        if [ "$file_updated" = false ]; then echo "  - All up to date."; fi
    done < <(find "$FUNCTIONS_DIR" -type f -name "$FILE_NAME" | sort)
}

process_apps
process_cloud_functions

print_separator
echo "Update process finished."