#!/bin/bash
# Initialize a new DeepWork session from a job definition
# Usage: bash skills/deepwork-runner/scripts/init-session.sh <job_name>

JOB_NAME="$1"
JOBS_DIR=".deepwork/jobs"
SESSIONS_DIR=".deepwork/sessions"

if [ -z "$JOB_NAME" ]; then
  echo "Usage: bash skills/deepwork-runner/scripts/init-session.sh <job_name>"
  exit 1
fi

JOB_FILE="$JOBS_DIR/$JOB_NAME/job.yml"
if [ ! -f "$JOB_FILE" ]; then
  echo "Error: Job not found at $JOB_FILE"
  exit 1
fi

# Generate session ID
TIMESTAMP=$(date +%s)
SESSION_ID="${JOB_NAME}_${TIMESTAMP}"
SESSION_DIR="$SESSIONS_DIR/$SESSION_ID"

# Create session directory
mkdir -p "$SESSION_DIR/reviews"

# Extract step IDs from job.yml (lines matching "- id: step_name")
STEP_IDS=$(grep '^\s*- id:' "$JOB_FILE" | sed 's/.*id:[[:space:]]*//' | tr -d '"')

# Build steps JSON
STEPS_JSON="{"
first=true
for step_id in $STEP_IDS; do
  if [ "$first" = true ]; then
    first=false
  else
    STEPS_JSON="$STEPS_JSON,"
  fi
  STEPS_JSON="$STEPS_JSON
    \"$step_id\": {
      \"status\": \"pending\",
      \"started_at\": null,
      \"completed_at\": null,
      \"outputs\": {},
      \"review\": null,
      \"attempts\": 0
    }"
done
STEPS_JSON="$STEPS_JSON
  }"

# Build step_order array
STEP_ORDER="["
first=true
for step_id in $STEP_IDS; do
  if [ "$first" = true ]; then
    first=false
  else
    STEP_ORDER="$STEP_ORDER, "
  fi
  STEP_ORDER="$STEP_ORDER\"$step_id\""
done
STEP_ORDER="$STEP_ORDER]"

# Get current timestamp
NOW=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Write state.json
cat > "$SESSION_DIR/state.json" << STATEEOF
{
  "session_id": "$SESSION_ID",
  "job_name": "$JOB_NAME",
  "job_path": "$JOB_FILE",
  "workflow": "",
  "status": "running",
  "started_at": "$NOW",
  "updated_at": "$NOW",
  "user_inputs": {},
  "output_base_path": "",
  "steps": $STEPS_JSON,
  "step_order": $STEP_ORDER,
  "current_step_index": 0,
  "max_review_attempts": 2
}
STATEEOF

echo "Session created: $SESSION_DIR"
echo "State file: $SESSION_DIR/state.json"
echo "Session ID: $SESSION_ID"
