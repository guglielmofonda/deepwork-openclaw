#!/bin/bash
# List available DeepWork jobs and active sessions
# Usage: bash skills/deepwork-runner/scripts/list-jobs.sh

JOBS_DIR=".deepwork/jobs"
SESSIONS_DIR=".deepwork/sessions"

echo "=== Available Workflows ==="
echo ""

if [ ! -d "$JOBS_DIR" ]; then
  echo "No jobs directory found at $JOBS_DIR"
  exit 0
fi

job_count=0
for job_dir in "$JOBS_DIR"/*/; do
  job_file="${job_dir}job.yml"
  if [ -f "$job_file" ]; then
    job_count=$((job_count + 1))
    # Extract name and summary from YAML (simple grep, no yq dependency)
    name=$(grep '^name:' "$job_file" | head -1 | sed 's/^name:[[:space:]]*//')
    summary=$(grep '^summary:' "$job_file" | head -1 | sed 's/^summary:[[:space:]]*//' | tr -d '"')
    version=$(grep '^version:' "$job_file" | head -1 | sed 's/^version:[[:space:]]*//' | tr -d '"')

    # Count steps
    step_count=$(grep -c '^\s*- id:' "$job_file" 2>/dev/null || echo "?")

    # List workflows
    workflows=$(grep -A1 '^\s*- name:' "$job_file" | grep 'name:' | sed 's/.*name:[[:space:]]*//' | tr -d '"' | paste -sd', ' -)

    echo "  $name (v$version)"
    echo "    $summary"
    echo "    Steps: $step_count | Workflows: $workflows"
    echo "    Path: $job_file"
    echo ""
  fi
done

if [ "$job_count" -eq 0 ]; then
  echo "  No jobs found. Use the deepwork-builder skill to create one."
  echo ""
fi

# Check for active sessions
echo "=== Active Sessions ==="
echo ""

if [ ! -d "$SESSIONS_DIR" ]; then
  echo "  No active sessions."
  exit 0
fi

session_count=0
for state_file in "$SESSIONS_DIR"/*/state.json; do
  if [ -f "$state_file" ]; then
    status=$(grep '"status"' "$state_file" | head -1 | sed 's/.*"status":[[:space:]]*"//' | sed 's/".*//')
    if [ "$status" = "running" ] || [ "$status" = "paused" ]; then
      session_count=$((session_count + 1))
      session_dir=$(dirname "$state_file")
      session_id=$(basename "$session_dir")
      job_name=$(grep '"job_name"' "$state_file" | head -1 | sed 's/.*"job_name":[[:space:]]*"//' | sed 's/".*//')
      workflow=$(grep '"workflow"' "$state_file" | head -1 | sed 's/.*"workflow":[[:space:]]*"//' | sed 's/".*//')
      updated=$(grep '"updated_at"' "$state_file" | head -1 | sed 's/.*"updated_at":[[:space:]]*"//' | sed 's/".*//')

      echo "  [$status] $job_name / $workflow"
      echo "    Session: $session_id"
      echo "    Last updated: $updated"
      echo "    State: $state_file"
      echo ""
    fi
  fi
done

if [ "$session_count" -eq 0 ]; then
  echo "  No active sessions."
fi
