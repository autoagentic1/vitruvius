#!/bin/bash
# .claude/hooks/blanket_integrity_check.sh
# Validates that all subagent definitions have consistent tool allowlists
# Run as: bash .claude/hooks/blanket_integrity_check.sh
# Also wired as a SubagentStop hook to detect violations at subagent completion

AGENTS_DIR="/Users/agentone/.claude/agents"
BLANKETS_DIR="/Users/agentone/.vitruvius/blankets"
VIOLATIONS=0
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# For each agent definition, check against its blanket JSON
for agent_file in "$AGENTS_DIR"/*.md; do
  agent_name=$(basename "$agent_file" .md)
  blanket_file="$BLANKETS_DIR/${agent_name}.json"

  if [ ! -f "$blanket_file" ]; then
    # No blanket defined — skip (main-level agents may not have blankets)
    continue
  fi

  # Extract tools from YAML frontmatter of agent .md
  AGENT_TOOLS=$(sed -n '/^---/,/^---/p' "$agent_file" | grep "^  - " | sed 's/^  - //' | sort)

  # Extract allowed tools from blanket JSON
  BLANKET_TOOLS=$(cat "$blanket_file" | jq -r '.allowed_tools[]' 2>/dev/null | sort)

  # Check for tools in agent frontmatter not in blanket
  while IFS= read -r tool; do
    if ! echo "$BLANKET_TOOLS" | grep -q "^${tool}$"; then
      echo "BLANKET VIOLATION: ${agent_name} has tool '${tool}' in frontmatter but not in blanket"
      VIOLATIONS=$((VIOLATIONS + 1))
    fi
  done <<< "$AGENT_TOOLS"
done

if [ $VIOLATIONS -gt 0 ]; then
  echo "{\"decision\": \"block\", \"reason\": \"BLANKET INTEGRITY: ${VIOLATIONS} violation(s) detected. Run blanket_integrity_check.sh for details.\"}"
  # Log violation
  echo "{\"timestamp\": \"$TIMESTAMP\", \"event\": \"blanket_integrity_violation\", \"count\": $VIOLATIONS}" >> "/Users/agentone/.vitruvius/provenance/integrity_checks.jsonl"
  exit 2
fi

echo "{\"decision\": \"allow\"}"
exit 0
