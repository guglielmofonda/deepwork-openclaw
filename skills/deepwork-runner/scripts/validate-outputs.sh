#!/bin/bash
# Validate that expected output files exist and are non-empty
# Usage: bash skills/deepwork-runner/scripts/validate-outputs.sh <session_dir> <step_id>

SESSION_DIR="$1"
STEP_ID="$2"

if [ -z "$SESSION_DIR" ] || [ -z "$STEP_ID" ]; then
  echo "Usage: bash skills/deepwork-runner/scripts/validate-outputs.sh <session_dir> <step_id>"
  exit 1
fi

STATE_FILE="$SESSION_DIR/state.json"
if [ ! -f "$STATE_FILE" ]; then
  echo "Error: State file not found at $STATE_FILE"
  exit 1
fi

# Extract output paths for this step from state.json
# Look for the step's outputs object
echo "=== Output Validation: $STEP_ID ==="
echo ""

all_pass=true

# Parse outputs from state.json using grep/sed (no jq dependency)
# This is a simple approach - the agent should also verify programmatically
in_step=false
in_outputs=false
while IFS= read -r line; do
  if echo "$line" | grep -q "\"$STEP_ID\""; then
    in_step=true
  fi
  if [ "$in_step" = true ] && echo "$line" | grep -q '"outputs"'; then
    in_outputs=true
    continue
  fi
  if [ "$in_outputs" = true ]; then
    # Check for end of outputs block
    if echo "$line" | grep -q '^[[:space:]]*}'; then
      in_outputs=false
      in_step=false
      continue
    fi
    # Extract file path
    filepath=$(echo "$line" | sed 's/.*":[[:space:]]*"//' | sed 's/".*//' | tr -d ',')
    if [ -n "$filepath" ] && [ "$filepath" != "{" ] && [ "$filepath" != "}" ]; then
      if [ -f "$filepath" ]; then
        size=$(wc -c < "$filepath" | tr -d ' ')
        if [ "$size" -gt 0 ]; then
          echo "  PASS: $filepath ($size bytes)"
        else
          echo "  FAIL: $filepath (empty file)"
          all_pass=false
        fi
      else
        echo "  FAIL: $filepath (file not found)"
        all_pass=false
      fi
    fi
  fi
done < "$STATE_FILE"

echo ""
if [ "$all_pass" = true ]; then
  echo "Result: ALL OUTPUTS VALID"
  exit 0
else
  echo "Result: SOME OUTPUTS MISSING OR EMPTY"
  exit 1
fi
