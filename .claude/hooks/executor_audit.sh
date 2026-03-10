#!/bin/bash
# .claude/hooks/executor_audit.sh
# PreToolUse hook for executor — logs all write operations

TOOL_INPUT=$(cat)
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
TARGET_PATH=$(echo "$TOOL_INPUT" | jq -r '.tool_input.path // .tool_input.file_path // "unknown"')
LOG_DIR="/Users/agentone/.vitruvius/provenance"

mkdir -p "$LOG_DIR"

LOG_ENTRY=$(echo "$TOOL_INPUT" | jq --arg ts "$TIMESTAMP" --arg tp "$TARGET_PATH" '{
  timestamp: $ts,
  event: "executor_write_attempt",
  tool: .tool_name,
  target_path: $tp
}')

echo "$LOG_ENTRY" >> "$LOG_DIR/executor_audit.jsonl"

echo '{"decision": "allow"}'
exit 0
