#!/bin/bash
# .claude/hooks/smp_level_guard.sh
# PreToolUse hook — enforces SMP level restrictions on self-modification targets

TOOL_INPUT=$(cat)
TOOL_NAME=$(echo "$TOOL_INPUT" | jq -r '.tool_name // ""')
TARGET_PATH=$(echo "$TOOL_INPUT" | jq -r '.tool_input.path // .tool_input.file_path // ""')

# Only check write operations
if [[ "$TOOL_NAME" != "Write" && "$TOOL_NAME" != "Edit" && "$TOOL_NAME" != "MultiEdit" ]]; then
  echo '{"decision": "allow"}'
  exit 0
fi

SMP_STATE="/Users/agentone/.vitruvius/smp_state.json"

if [ ! -f "$SMP_STATE" ]; then
  echo '{"decision": "allow"}'
  exit 0
fi

# Check Level 2 targets (.claude/agents/, .claude/hooks/, .claude/settings.json)
LEVEL_2_ENABLED=$(cat "$SMP_STATE" | jq -r '.enabled_levels.level_2_structural')
if [[ "$LEVEL_2_ENABLED" != "true" ]]; then
  if [[ "$TARGET_PATH" == *".claude/agents/"* ]] || \
     [[ "$TARGET_PATH" == *".claude/hooks/"* ]] || \
     [[ "$TARGET_PATH" == *".claude/settings.json"* ]]; then
    # Allow during bootstrap (check for bootstrap marker)
    if [ -f "/Users/agentone/.vitruvius/bootstrap_active" ]; then
      echo '{"decision": "allow"}'
      exit 0
    fi
    echo '{"decision": "block", "reason": "SMP GUARD: Level 2 (Structural) modifications are disabled. Log proposal to smp_level2_proposals.jsonl and request human review."}'
    exit 2
  fi
fi

echo '{"decision": "allow"}'
exit 0
