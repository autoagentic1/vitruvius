---
name: blanket-integrity
description: >
  Validates that all subagent Markov blanket definitions are consistent
  with their agent frontmatter. Run after any SMP Level 2 modification
  and at the start of any session involving structural changes.
---

# Blanket Integrity Validation

Run this skill after any structural modification or when suspecting a blanket violation.

## Quick Check
```bash
bash /Users/agentone/.claude/hooks/blanket_integrity_check.sh
```

## Full Audit Procedure

### 1. Parse All Agent Definitions
For each `.claude/agents/*.md`:
- Extract YAML frontmatter `tools` list
- Extract `disallowedTools` list

### 2. Cross-Reference Blanket JSONs
For each agent, check `.vitruvius/blankets/AGENT_NAME.json`:
- `allowed_tools` must match frontmatter `tools`
- No tool should appear in both allowed and disallowed

### 3. Role Invariant Check
| Agent | Must NOT have | Must have |
|---|---|---|
| observer | Write, Edit, MultiEdit, Agent | Read, Bash |
| inferencer | Write, Edit, Bash, Agent | Read, Grep |
| evaluator | Write, Edit, MultiEdit | Read, Bash |
| executor | (none blocked) | Read, Write, Bash |
| self-model | Write, Edit, Bash, Agent | Read |
| forager | Write, Edit, MultiEdit | Read, WebSearch |
| branch-evaluator | Write, Edit, MultiEdit, Agent | Read, Bash |
| blanket-auditor | Write, Edit, Bash, Agent | Read |

### 4. Cascade Check
Identify any agent that can spawn another with broader permissions:
- Agent A has `Agent` tool → can spawn Agent B
- If Agent B has Write → A has transitive write access
- Flag any case where transitive access exceeds intended blanket

### 5. Fix Violations
For each violation:
- If frontmatter has extra tool: remove from frontmatter OR add to blanket with justification
- If blanket has tool not in frontmatter: sync frontmatter to match blanket (blanket is authoritative)
