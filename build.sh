#!/bin/bash

source /opt/buildpiper/shell-functions/functions.sh
source /opt/buildpiper/shell-functions/log-functions.sh
source /opt/buildpiper/shell-functions/str-functions.sh
source /opt/buildpiper/shell-functions/file-functions.sh
source /opt/buildpiper/shell-functions/aws-functions.sh


code="$WORKSPACE/$CODEBASE_DIR"
logInfoMessage "${code}/${CODE_PATH}"

logInfoMessage "I'll share infra cost"

sleep $SLEEP_DURATION

logInfoMessage "Executing command"
logInfoMessage "Calculatig Cost !!!"

if [[ -z "$INFRACOST_API_KEY" || "$INFRACOST_API_KEY" == "xxxx" ]]; then
    add_event "API KEY CHECK" "Failed" "API_KEY_MISSING" "Set INFRACOST_API_KEY."
    logErrorMessage "Infracost API key not found."
    logErrorMessage "Please set INFRACOST_API_KEY environment variable"
    exit 1
fi
add_event "API KEY CHECK" "Successful" "Key Provided" "Infracost API key is configured."

TARGET_DIR="$code/${CODE_PATH}"

if [[ ! -d "$TARGET_DIR" ]]; then
    add_event "CODE PATH VALIDATION" "Failed" "CODE_PATH_NOT_FOUND" "Directory does not exist: $TARGET_DIR"
    logErrorMessage "Directory does not exist: $TARGET_DIR"
    exit 1
else
    if cd "$TARGET_DIR"; then
        logInfoMessage "Changed directory to $TARGET_DIR"
    else
        add_event "CODE PATH VALIDATION" "Failed" "CODE_PATH_INACCESSIBLE" "Cannot enter $TARGET_DIR"
        logErrorMessage "Failed to change directory to $TARGET_DIR"
        exit 1
    fi
fi

add_event "CODE PATH VALIDATION" "Successful" "Path Found" "Changed directory to $TARGET_DIR"

infracost breakdown --path .
TASK_STATUS=$?

if [[ "$TASK_STATUS" -eq 0 ]]; then
    add_event "INFRACOST BREAKDOWN" "Successful" "Estimate Generated" "See step logs for the cost breakdown."
else
    add_event "INFRACOST BREAKDOWN" "Failed" "INFRACOST_ERROR" "Infracost exited with code $TASK_STATUS. See step logs."
fi

saveTaskStatus "$TASK_STATUS" "$ACTIVITY_SUB_TASK_CODE"
