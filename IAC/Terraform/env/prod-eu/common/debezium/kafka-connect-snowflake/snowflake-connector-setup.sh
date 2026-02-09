#!/bin/sh
echo "Snowflake connector setup sidecar initiated on $(hostname)"
podname=$(hostname)
ordinal="${podname##*-}"
if [ "$ordinal" = "0" ]; then
  echo "Running connector setup on pod $podname..."
  echo "Waiting for Kafka Connect REST API on localhost:8083..."
  while [ "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8083/connectors)" != "200" ]; do
    echo "Kafka Connect not ready yet. Retrying in 10 seconds..."
    sleep 10
  done
  echo "Kafka Connect is UP! Proceeding with connector management."
  
  for file in $(ls /config/*.json | sort); do
    if [ ! -f "$file" ]; then
      echo "No JSON files found in /config/. Skipping connector setup."
      continue
    fi
    connector_name=$(jq -r '.name' "$file")
    if [ -z "$connector_name" -o "$connector_name" = "null" ]; then
      echo "WARNING: Could not extract connector name from $file. Skipping." >&2
      continue
    fi
    
    # Replace placeholders with actual values from secrets
    temp_full_config_file="/tmp/${connector_name}_full.json"
    echo "Applying substitutions for connector: $connector_name from $file to $temp_full_config_file"
    jq --arg user "$SNOWFLAKE_USER" \
       --arg key "$SNOWFLAKE_PRIVATE_KEY" \
       --arg url "$SNOWFLAKE_URL" \
       '.config["snowflake.user.name"] = $user |
        .config["snowflake.private.key"] = $key |
        .config["snowflake.url.name"] = $url' "$file" > "$temp_full_config_file"
    
    echo "Checking status of connector: $connector_name"
    status_code=$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8083/connectors/$connector_name)
    
    if [ "$status_code" = "200" ]; then
      echo "Connector '$connector_name' already exists (HTTP status: $status_code). Attempting to update using PUT."
      curl_status=$(jq '.config' "$temp_full_config_file" | curl -s -o /dev/null -w '%{http_code}' -X PUT -H "Content-Type: application/json" --data @- http://localhost:8083/connectors/$connector_name/config)
      if [ "$curl_status" = "200" ]; then
        echo "Successfully updated connector '$connector_name' (HTTP status: $curl_status)."
      else
        echo "ERROR: Failed to update connector '$connector_name' (HTTP status: $curl_status). Check Kafka Connect logs." >&2
      fi
    else
      echo "Connector '$connector_name' does not exist (HTTP status: $status_code). Creating it using POST."
      curl_status=$(curl -s -o /dev/null -w '%{http_code}' -X POST -H "Content-Type: application/json" --data "@$temp_full_config_file" http://localhost:8083/connectors)
      if [ "$curl_status" = "201" ]; then 
        echo "Successfully created connector '$connector_name' (HTTP status: $curl_status)."
      else
        echo "ERROR: Failed to create connector '$connector_name' (HTTP status: $curl_status). Check Kafka Connect logs." >&2
      fi
    fi
    echo "---"
    rm "$temp_full_config_file"
    sleep 1 
  done
  echo "All connectors processed by pod $podname."
  echo "Connector setup complete. Monitoring will start next."
else
  echo "Not the primary pod (not index 0). Skipping connector setup."
fi
