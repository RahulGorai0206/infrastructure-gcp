#!/bin/bash
# ABOUTME: Monitors Kafka Connect connectors and reports metrics to Datadog via API v2

set -e

DD_API_KEY="${DD_API_KEY}"
ENVIRONMENT="${ENVIRONMENT:-production}"
POLL_INTERVAL="${POLL_INTERVAL:-600}"
DD_API_URL="${DD_API_URL:-https://api.datadoghq.com}"

CONNECT_HOST="${CONNECT_HOST:-localhost}"
CONNECT_PORT="${CONNECT_PORT:-8083}"
METRIC_PREFIX="${METRIC_PREFIX:-kafka_connect}"

send_metric() {
  local metric_name=$1
  local value=$2
  local tags=$3
  
  if [ -z "$DD_API_KEY" ]; then
    echo "Warning: DD_API_KEY not set, skipping metric" >&2
    return
  fi
  
  local full_metric_name="${METRIC_PREFIX}.${metric_name}"
  local timestamp=$(date +%s)
  
  # Convert comma-separated tags to JSON array format
  local tags_array=""
  if [ -n "$tags" ]; then
    tags_array=$(echo "$tags" | tr ',' '\n' | jq -R . | jq -s .)
  else
    tags_array="[]"
  fi
  
  # Build JSON payload matching Datadog API v2 format
  local payload=$(jq -n \
    --arg metric "$full_metric_name" \
    --argjson timestamp "$timestamp" \
    --argjson value "$value" \
    --argjson tags "$tags_array" \
    --argjson type 3 \
    '{series: [{metric: $metric, type: $type, points: [{timestamp: $timestamp, value: $value}], tags: $tags}]}')
  
  local response=$(curl -s -X POST "${DD_API_URL}/api/v2/series" \
    -H "Content-Type: application/json" \
    -H "DD-API-KEY: ${DD_API_KEY}" \
    -d "$payload" \
    2>&1)
  
  echo "Datadog API response: $response"
}

check_connectors() {
  local connectors=$(curl -s "http://${CONNECT_HOST}:${CONNECT_PORT}/connectors" | jq -r '.[]' 2>/dev/null || echo "")
  echo "connectors: $connectors"
  for connector in $connectors; do
    local status=$(curl -s "http://${CONNECT_HOST}:${CONNECT_PORT}/connectors/${connector}/status" 2>/dev/null || echo "{}")
    
    local connector_state=$(echo "$status" | jq -r '.connector.state // "UNKNOWN"')
    local task_count=$(echo "$status" | jq -r '.tasks | length // 0')
    local all_running=true
    local has_failed=false
    
    for i in $(seq 0 $((task_count - 1))); do
      local task_state=$(echo "$status" | jq -r ".tasks[${i}].state // \"UNKNOWN\"")
      local task_id=$(echo "$status" | jq -r ".tasks[${i}].id // ${i}")
      echo "connector_name: ${connector} task_id: ${task_id} task_state: ${task_state}"
      if [ "$task_state" != "RUNNING" ]; then
        all_running=false
        if [ "$task_state" = "FAILED" ]; then
          has_failed=true
        fi
      fi
    done
    
    local overall_state="UNKNOWN"
    if [ "$connector_state" = "RUNNING" ] && [ "$all_running" = "true" ]; then
      overall_state="RUNNING"
    elif [ "$has_failed" = "true" ]; then
      overall_state="FAILED"
    fi
    
    local tags="connector:${connector},state:${overall_state},environment:${ENVIRONMENT}"
    send_metric "connector.status" 1 "$tags"
  done

}

main() {
  echo "Starting Kafka Connect monitoring (polling every ${POLL_INTERVAL}s)"
  
  while true; do
    check_connectors
    sleep "$POLL_INTERVAL"
  done
}

main "$@"

