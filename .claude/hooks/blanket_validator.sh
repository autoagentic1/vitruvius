#!/bin/bash
# .claude/hooks/blanket_validator.sh
# PreToolUse hook — validates that tool calls respect blanket definitions

TOOL_INPUT=$(cat)
TOOL_NAME=$(echo "$TOOL_INPUT" | jq -r '.tool_name // ""')
AGENT_TYPE=$(echo "$TOOL_INPUT" | jq -r '.agent_type // "main"')

BLANKET_FILE="/Users/agentone/.vitruvius/blankets/${AGENT_TYPE}.json"

if [ ! -f "$BLANKET_FILE" ]; then
  # No blanket defined for this agent type — allow (main agent has no restrictions)
  echo '{"decision": "allow"}'
  exit 0
fi

ALLOWED=$(cat "$BLANKET_FILE" | jq -r '.allowed_tools[]' 2>/dev/null)

if [ -z "$TOOL_NAME" ]; then
  echo '{"decision": "allow"}'
  exit 0
fi

if echo "$ALLOWED" | grep -q "^${TOOL_NAME}$"; then
  echo '{"decision": "allow"}'
  exit 0
else
  echo "{\"decision\": \"block\", \"reason\": \"BLANKET VIOLATION: ${AGENT_TYPE} cannot use ${TOOL_NAME}\"}"
  exit 2
fi
