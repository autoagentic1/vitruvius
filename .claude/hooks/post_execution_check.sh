#!/bin/bash
# .claude/hooks/post_execution_check.sh
# PostToolUse hook for executor Bash — logs execution results

TOOL_INPUT=$(cat)
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
LOG_DIR="/Users/agentone/.vitruvius/provenance"

mkdir -p "$LOG_DIR"

LOG_ENTRY=$(echo "$TOOL_INPUT" | jq --arg ts "$TIMESTAMP" '{
  timestamp: $ts,
  event: "executor_bash_result",
  tool: .tool_name,
  command: (.tool_input.command // ""),
  exit_code: (.tool_response.exit_code // null)
}')

echo "$LOG_ENTRY" >> "$LOG_DIR/executor_audit.jsonl"
echo '{"decision": "allow"}'
exit 0
