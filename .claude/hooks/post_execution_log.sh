#!/bin/bash
# .claude/hooks/post_execution_log.sh
# PostToolUse hook — logs all Bash executions to provenance trail

TOOL_INPUT=$(cat)
TOOL_NAME=$(echo "$TOOL_INPUT" | jq -r '.tool_name // ""')
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
LOG_DIR="/Users/agentone/.vitruvius/provenance"

mkdir -p "$LOG_DIR"

LOG_ENTRY=$(echo "$TOOL_INPUT" | jq --arg ts "$TIMESTAMP" '{
  timestamp: $ts,
  tool: .tool_name,
  command: (.tool_input.command // ""),
  exit_code: (.tool_response.exit_code // null),
  output_hash: (.tool_response.output | if . then (. | length | tostring) else "null" end)
}')

echo "$LOG_ENTRY" >> "$LOG_DIR/execution_log.jsonl"
echo '{"decision": "allow"}'
exit 0
