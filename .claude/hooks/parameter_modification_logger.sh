#!/bin/bash
# .claude/hooks/parameter_modification_logger.sh
# PostToolUse hook — logs all Level 0 parameter modifications

TOOL_INPUT=$(cat)
TOOL_NAME=$(echo "$TOOL_INPUT" | jq -r '.tool_name // ""')
TARGET_PATH=$(echo "$TOOL_INPUT" | jq -r '.tool_input.path // .tool_input.file_path // ""')
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Only log writes to precision.json or benchmark_targets.json
if [[ "$TARGET_PATH" != *"precision.json"* ]] && \
   [[ "$TARGET_PATH" != *"benchmark_targets.json"* ]]; then
  echo '{"decision": "allow"}'
  exit 0
fi

LOG_DIR="/Users/agentone/.vitruvius"
mkdir -p "$LOG_DIR"

LOG_ENTRY=$(echo "$TOOL_INPUT" | jq --arg ts "$TIMESTAMP" --arg tp "$TARGET_PATH" '{
  timestamp: $ts,
  event: "smp_level_0_modification",
  target: $tp,
  tool: .tool_name
}')

echo "$LOG_ENTRY" >> "$LOG_DIR/smp_modifications.jsonl"
echo '{"decision": "allow"}'
exit 0
