#!/bin/bash
# .claude/hooks/post_merge_resolution.sh
# PostToolUse hook — triggers resolution protocol after git merge

TOOL_INPUT=$(cat)
COMMAND=$(echo "$TOOL_INPUT" | jq -r '.tool_input.command // ""')
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Only act on git merge commands
if ! echo "$COMMAND" | grep -q "git merge"; then
  echo '{"decision": "allow"}'
  exit 0
fi

LOG_DIR="/Users/agentone/.vitruvius/bifurcations"
mkdir -p "$LOG_DIR"

# Log the merge event for resolution protocol
MERGE_LOG=$(echo "$TOOL_INPUT" | jq --arg ts "$TIMESTAMP" '{
  timestamp: $ts,
  event: "git_merge",
  command: (.tool_input.command // ""),
  exit_code: (.tool_response.exit_code // null),
  status: "awaiting_resolution"
}')

echo "$MERGE_LOG" >> "$LOG_DIR/merge_events.jsonl"

echo '{"decision": "allow"}'
exit 0
