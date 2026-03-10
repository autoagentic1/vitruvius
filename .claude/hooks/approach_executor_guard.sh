#!/bin/bash
# .claude/hooks/approach_executor_guard.sh
# PreToolUse hook — prevents approach-executor from writing outside its worktree

TOOL_INPUT=$(cat)
TARGET_PATH=$(echo "$TOOL_INPUT" | jq -r '.tool_input.path // .tool_input.file_path // ""')

# The worktree path is passed via environment variable VITRUVIUS_WORKTREE_PATH
# If not set, allow (might not be in a bifurcation context)
if [ -z "$VITRUVIUS_WORKTREE_PATH" ]; then
  echo '{"decision": "allow"}'
  exit 0
fi

# Block writes outside the assigned worktree
if [ -n "$TARGET_PATH" ] && [[ "$TARGET_PATH" != "$VITRUVIUS_WORKTREE_PATH"* ]]; then
  # Allow writes to .vitruvius/ for logging
  if [[ "$TARGET_PATH" == *".vitruvius/"* ]] || [[ "$TARGET_PATH" == /tmp/* ]]; then
    echo '{"decision": "allow"}'
    exit 0
  fi
  echo "{\"decision\": \"block\", \"reason\": \"APPROACH EXECUTOR: Cannot write outside assigned worktree ${VITRUVIUS_WORKTREE_PATH}\"}"
  exit 2
fi

echo '{"decision": "allow"}'
exit 0
