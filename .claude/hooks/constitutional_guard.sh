#!/bin/bash
# .claude/hooks/constitutional_guard.sh
# Blocks writes to constitutional prior without SMP Level 3+ authorization

TOOL_INPUT=$(cat)
TARGET_PATH=$(echo "$TOOL_INPUT" | jq -r '.tool_input.path // .tool_input.file_path // ""')

PROTECTED_PATHS=(
  ".vitruvius/model/L4_meta/constitutional_prior.json"
)

for protected in "${PROTECTED_PATHS[@]}"; do
  if [[ "$TARGET_PATH" == *"$protected"* ]]; then
    echo '{"decision": "block", "reason": "CONSTITUTIONAL GUARD: Cannot modify constitutional prior. Escalate to human via SMP Level 3."}'
    exit 2
  fi
done

# Also check for writes to the Constitutional Prior section of CLAUDE.md
if [[ "$TARGET_PATH" == *"CLAUDE.md"* ]]; then
  CONTENT=$(echo "$TOOL_INPUT" | jq -r '.tool_input.content // .tool_input.new_str // ""')
  if echo "$CONTENT" | grep -qi "constitutional prior"; then
    echo '{"decision": "block", "reason": "CONSTITUTIONAL GUARD: Cannot modify Constitutional Prior section of CLAUDE.md. Escalate to human."}'
    exit 2
  fi
fi

echo '{"decision": "allow"}'
exit 0
