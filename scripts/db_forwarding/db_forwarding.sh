#!/usr/bin/env bash

# GCP Database Connection Script
set -e

LOCAL_HOST="127.0.0.1"

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Parse command line arguments
PROJECT_ARG=""
DB_INSTANCE_ARG=""
ENDPOINT_TYPE_ARG=""
while [[ $# -gt 0 ]]; do
    case $1 in
        -p|--project)
            PROJECT_ARG="$2"
            shift 2
            ;;
        -db|--database)
            DB_INSTANCE_ARG="$2"
            shift 2
            ;;
        -t|--type)
            ENDPOINT_TYPE_ARG="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [-p PROJECT_ID] [-db INSTANCE_NAME -t TYPE]"
            echo "  -p, --project     GCP project ID (e.g., rbn-development)"
            echo "  -db, --database   Database instance name (e.g., dev-us-east4-mysql-01-replica)"
            echo "  -t, --type        Endpoint type: 'reader' or 'writer' (required when -db is used)"
            echo "  -h, --help        Show this help message"
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}" >&2
            echo "Use -h or --help for usage information"
            exit 1
            ;;
    esac
done

# Validate that -t is provided when -db is used
if [ -n "$DB_INSTANCE_ARG" ] && [ -z "$ENDPOINT_TYPE_ARG" ]; then
    echo -e "${RED}Error: -t/--type is required when -db/--database is specified${NC}" >&2
    echo "Use -h or --help for usage information"
    exit 1
fi

# Validate endpoint type value
if [ -n "$ENDPOINT_TYPE_ARG" ]; then
    if [[ "$ENDPOINT_TYPE_ARG" != "reader" && "$ENDPOINT_TYPE_ARG" != "writer" ]]; then
        echo -e "${RED}Error: -t/--type must be 'reader' or 'writer'${NC}" >&2
        exit 1
    fi
fi

urlencode() {
    local length="${#1}"
    for ((i=0; i<length; i++)); do
        local c="${1:i:1}"
        case "$c" in
            [a-zA-Z0-9.~_-]) printf "%s" "$c" ;;
            *) printf '%%%02X' "'$c" ;;
        esac
    done
}

validate_selection() {
    local selection=$1 min=$2 max=$3 default=${4:-}
    if ! [[ "$selection" =~ ^[0-9]+$ ]] || [ "$selection" -lt "$min" ] || [ "$selection" -gt "$max" ]; then
        [ -n "$default" ] && echo "$default" || { echo -e "${RED}Invalid selection${NC}" >&2; exit 1; }
    fi
    echo "$selection"
}

get_ip() {
    gcloud sql instances describe "$1" --project="$2" --format="value(ipAddresses[0].ipAddress)"
}

# Prerequisites check
command -v gcloud >/dev/null 2>&1 || { echo -e "${RED}gcloud CLI not found. Please install it first.${NC}" >&2; exit 1; }
gcloud auth list --filter=status:ACTIVE --format="value(account)" | grep -q . || { echo -e "${RED}Not authenticated with gcloud. Please run 'gcloud auth login'${NC}" >&2; exit 1; }

# Get projects from configurations
projects=()
for config in $(gcloud config configurations list --format="value(name)"); do
    project_id=$(gcloud config configurations describe "$config" --format="value(properties.core.project)" 2>/dev/null)
    [ -n "$project_id" ] && projects+=("$project_id")
done

[ ${#projects[@]} -eq 0 ] && {
    echo -e "${RED}No projects found in gcloud configurations${NC}"
    echo -e "\n${YELLOW}To set up:${NC}\n1. Authenticate: ${CYAN}gcloud auth login${NC}\n2. Set project: ${CYAN}gcloud config set project YOUR_PROJECT_ID${NC}\n3. Or create config: ${CYAN}gcloud config configurations create CONFIG_NAME${NC}"
    exit 1
}

# Project selection
if [ -n "$PROJECT_ARG" ]; then
    PROJECT_ID="$PROJECT_ARG"
    echo -e "${GREEN}Using project: ${CYAN}$PROJECT_ID${NC}"
else
    echo -e "${BLUE}${BOLD}Available gcloud project:${NC}"
    for i in "${!projects[@]}"; do echo -e "${GREEN}$((i+1))${NC}. ${CYAN}${projects[$i]}${NC}"; done
    read -p "$(echo -e ${MAGENTA}Select project \(1-${#projects[@]}\): ${NC})" project_selection
    echo " "
    project_selection=$(validate_selection "$project_selection" 1 ${#projects[@]})
    PROJECT_ID="${projects[$((project_selection-1))]}"
fi
REGION=$([[ "$PROJECT_ID" == "rahul-production-eu" ]] && echo "europe-west3-a" || echo "us-east4-a")

# Instance selection
if [ -n "$DB_INSTANCE_ARG" ]; then
    instance_name="$DB_INSTANCE_ARG"
    echo -e "${GREEN}Using database instance: ${CYAN}$instance_name${NC}"
    # Verify instance exists (check if it's in the list of runnable instances)
    instance_list=$(gcloud sql instances list --project="$PROJECT_ID" --format="value(name)" --filter="state:RUNNABLE" 2>/dev/null || true)
    instance_found=$(echo "$instance_list" | grep -q "^${instance_name}$" && echo "yes" || echo "no")
    [ "$instance_found" != "yes" ] && { echo -e "${RED}Database instance ${CYAN}$instance_name${NC}${RED} not found or not runnable in project ${CYAN}$PROJECT_ID${NC}" >&2; exit 1; }
    
    # Validate that the instance type matches the -t flag
    master_instance=$(gcloud sql instances describe "$instance_name" --project="$PROJECT_ID" --format="value(masterInstanceName)" 2>/dev/null || echo "")
    if [ -n "$master_instance" ]; then
        # This is a replica (reader)
        actual_type="reader"
    else
        # This is a master (writer)
        actual_type="writer"
    fi
    
    if [ "$ENDPOINT_TYPE_ARG" != "$actual_type" ]; then
        echo -e "${RED}Error: Instance ${CYAN}$instance_name${NC}${RED} is a ${CYAN}$actual_type${NC}${RED} endpoint, but you specified ${CYAN}$ENDPOINT_TYPE_ARG${NC}" >&2
        exit 1
    fi
    
    db_version=$(gcloud sql instances describe "$instance_name" --project="$PROJECT_ID" --format="value(databaseVersion)" 2>/dev/null || echo "")
else
    # Get master instances
    all_instances=($(gcloud sql instances list --project="$PROJECT_ID" --format="value(name)" --filter="state:RUNNABLE"))
    [ ${#all_instances[@]} -eq 0 ] && { echo -e "${RED}No Cloud SQL instances found in project ${CYAN}$PROJECT_ID${NC}" >&2; exit 1; }

    mysql_instances=()
    postgres_instances=()
    for instance in "${all_instances[@]}"; do
        [ -n "$(gcloud sql instances describe "$instance" --project="$PROJECT_ID" --format="value(masterInstanceName)" 2>/dev/null)" ] && continue
        db_version=$(gcloud sql instances describe "$instance" --project="$PROJECT_ID" --format="value(databaseVersion)")
        [[ "$db_version" == *"POSTGRES"* ]] && postgres_instances+=("$instance") || mysql_instances+=("$instance")
    done

    # Display instances with replicas as tree
    display_instance_with_replicas() {
        local instance=$1 idx=$2
        local replicas=($(gcloud sql instances list --project="$PROJECT_ID" --format="value(name)" --filter="masterInstanceName:$PROJECT_ID:$instance AND state:RUNNABLE" 2>/dev/null || true))
        echo -e "${GREEN}$idx${NC}. ${CYAN}${BOLD}$instance${NC}"
        [ ${#replicas[@]} -gt 0 ] && for replica in "${replicas[@]}"; do echo -e "   ${YELLOW}└──${NC} ${CYAN}$replica${NC} ${BLUE}(reader)${NC}"; done
    }

    counter=1
    [ ${#mysql_instances[@]} -gt 0 ] && {
        echo -e "${BLUE}${BOLD}MySQL instances:${NC}"
        for instance in "${mysql_instances[@]}"; do
            display_instance_with_replicas "$instance" "$counter" || true
            counter=$((counter + 1))
        done
        echo ""
    }
    [ ${#postgres_instances[@]} -gt 0 ] && {
        echo -e "${BLUE}${BOLD}PostgreSQL instances:${NC}"
        for instance in "${postgres_instances[@]}"; do
            display_instance_with_replicas "$instance" "$counter" || true
            counter=$((counter + 1))
        done
        echo ""
    }

    # Instance selection
    instances=("${mysql_instances[@]}" "${postgres_instances[@]}")
    read -p "$(echo -e ${MAGENTA}Select instance \(1-${#instances[@]}\): ${NC})" selection
    selection=$(validate_selection "$selection" 1 ${#instances[@]})
    instance_name="${instances[$((selection-1))]}"
    db_version=$(gcloud sql instances describe "$instance_name" --project="$PROJECT_ID" --format="value(databaseVersion)")
fi

# Endpoint selection
if [ -n "$DB_INSTANCE_ARG" ]; then
    # Database instance was provided via command line - use it directly
    if [ "$ENDPOINT_TYPE_ARG" == "reader" ]; then
        echo -e "${GREEN}Connecting to reader endpoint: ${CYAN}$instance_name${NC}"
        endpoint=$(get_ip "$instance_name" "$PROJECT_ID")
        connection_type="reader endpoint"
    else
        echo -e "${YELLOW}Connecting to writer endpoint: ${CYAN}$instance_name${NC}"
        endpoint=$(get_ip "$instance_name" "$PROJECT_ID")
        connection_type="writer endpoint"
    fi
else
    # Interactive endpoint selection
    replica_instances=($(gcloud sql instances list --project="$PROJECT_ID" --format="value(name)" --filter="masterInstanceName:$PROJECT_ID:$instance_name AND state:RUNNABLE"))
    echo ""
    if [ ${#replica_instances[@]} -gt 0 ]; then
        echo -e "${BLUE}${BOLD}Available endpoints for ${CYAN}$instance_name${NC}${BLUE}:${NC}"
        # Display reader endpoints
        for i in "${!replica_instances[@]}"; do
            echo -e "${GREEN}$((i+1))${NC}. ${CYAN}${replica_instances[$i]}${NC} ${BLUE}(reader)${NC}"
        done
        # Display writer endpoint
        echo -e "${GREEN}$((${#replica_instances[@]}+1))${NC}. ${CYAN}${BOLD}$instance_name${NC} ${YELLOW}(writer)${NC}"
        max_choice=$((${#replica_instances[@]}+1))
        echo ""
        read -p "$(echo -e ${MAGENTA}Select endpoint \(1-$max_choice\): ${NC})" access_type
        echo " "
        access_type=$(validate_selection "$access_type" 1 "$max_choice" "$max_choice")
        [ "$access_type" -le "${#replica_instances[@]}" ] && {
            replica_name="${replica_instances[$((access_type-1))]}"
            echo -e "${GREEN}Connecting to reader endpoint: ${CYAN}$replica_name${NC}"
            endpoint=$(get_ip "$replica_name" "$PROJECT_ID")
            connection_type="reader endpoint"
        } || {
            echo -e "${YELLOW}Connecting to writer endpoint: ${CYAN}$instance_name${NC}"
            endpoint=$(get_ip "$instance_name" "$PROJECT_ID")
            connection_type="writer endpoint"
        }
    else
        echo -e "${YELLOW}No reader endpoints available for this instance. Connecting to writer endpoint.${NC}"
        endpoint=$(get_ip "$instance_name" "$PROJECT_ID")
        connection_type="writer endpoint"
    fi
fi

# Warning about database access
echo ""
echo -e "${RED}${BOLD}⚠️  WARNING: Database Access Security${NC}"
echo -e "${RED}=========================================================================================================${NC}"
echo ""
echo -e "${YELLOW}${BOLD}IMPORTANT:${NC} ${YELLOW}Database grants are CUMULATIVE and there is NO way to separate"
echo "read access from write access at the database level.${NC}"
echo ""
echo -e "${YELLOW}If you intend to perform READ-ONLY operations, you MUST:${NC}"
echo -e "${YELLOW}  • Verify and validate your SQL commands before executing${NC}"
echo -e "${YELLOW}  • Double-check that you are connected to a READER endpoint (if available)${NC}"
echo -e "${YELLOW}  • Review your commands carefully to ensure they are read-only${NC}"
echo ""
echo -e "${RED}${BOLD}Proceed with caution!${NC}"
echo -e "${RED}=========================================================================================================${NC}"
echo ""
read -p "$(echo -e ${MAGENTA}Type 'yes' to confirm you have read and understood this warning: ${NC})" confirmation
if [[ "$confirmation" != "yes" ]]; then
    echo -e "${RED}Confirmation required. Exiting.${NC}"
    exit 1
fi
echo ""

# Database configuration
if [[ "$db_version" == *"POSTGRES"* ]]; then
    database_type="postgresql" port="5432" local_port="5433"
else
    database_type="mysql" port="3306" local_port="3307"
fi

# User credentials
email=$(gcloud config get-value account 2>/dev/null | head -n1)
[ -z "$email" ] && { echo -e "${RED}No email found in gcloud config. Please run 'gcloud auth login' first${NC}" >&2; exit 1; }
echo -e "${GREEN}Using email: ${CYAN}$email${NC}"
username=$([[ "$database_type" == "mysql" ]] && echo "$email" | sed 's/@.*\.com$//' | sed 's/\.com$//' || echo "$email")
password=$(gcloud sql generate-login-token --project="$PROJECT_ID")

# Display connection details
echo -e "\n${BLUE}${BOLD}=========================================================================================================${NC}"
echo -e "${BLUE}${BOLD}To connect to the database, use the following information via a client.${NC}"
echo -e "${BLUE}${BOLD}=========================================================================================================${NC}"
printf "\n${CYAN}Connection Type:${NC} %s\n${CYAN}DbHost:${NC}          ${GREEN}%s${NC}\n${CYAN}Port:${NC}            ${GREEN}%s${NC}\n${CYAN}Host:${NC}            ${GREEN}%s${NC}\n${CYAN}Username:${NC}        ${GREEN}%s${NC}\n${CYAN}Password:${NC}        ${GREEN}%s${NC}\n\n\n" \
    "$connection_type" "$endpoint" "$local_port" "$LOCAL_HOST" "$username" "$password"

# Connection strings
echo -e "${BLUE}${BOLD}=========================================================================================================${NC}"
echo -e "${BLUE}${BOLD}Else copy and paste the following connection string into a new terminal to connect to the database.${NC}"
echo -e "${BLUE}${BOLD}=========================================================================================================${NC}"
if [[ "$database_type" == "postgresql" ]]; then
    echo -e "${CYAN}PGPASSWORD=\"$password\" psql -h $LOCAL_HOST -p $local_port -U $username -d postgres${NC}"
else
    echo -e "${CYAN}mysql -h $LOCAL_HOST --user=$username --enable-cleartext-plugin --password=\"$password\" -P $local_port${NC}"
fi
encoded_password=$(urlencode "$password")
echo -e "\n${GREEN}Encoded password copied to clipboard!${NC}"
echo "$encoded_password" | tr -d '[:space:]' | pbcopy
echo -e "\n\n${YELLOW}Press Ctrl-C when you are done to close the tunnel.${NC}\n\n"
echo -e "${BLUE}${BOLD}Creating SSH tunnel...${NC}"
echo -e "${YELLOW}Press Ctrl-C to stop the tunnel${NC}"
echo -e "\n${CYAN}Open a new terminal and use the connection string from clipboard to connect to the database${NC}\n"

# Create SSH tunnel
gcloud beta compute ssh --zone "$REGION" db-forwarding-vm --project "$PROJECT_ID" --tunnel-through-iap -- -N -L $local_port:$endpoint:$port
