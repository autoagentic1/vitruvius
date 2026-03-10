---
name: smp-level2-workflow
description: >
  Level 2 structural modification workflow. Activates only when
  smp_state.json has level_2_structural: true AND a validated proposal
  exists in smp_level2_proposals.jsonl. Requires blanket integrity audit.
---

# SMP Level 2: Structural Modification Workflow

## Prerequisites (ALL must be true)
1. `.vitruvius/smp_state.json` has `"level_2_structural": true`
2. A validated proposal exists in `.vitruvius/smp_level2_proposals.jsonl`
3. PE evidence: persistence ≥ 5, precision_weighted_magnitude ≥ 0.75
4. Architectural analysis document exists
5. Human has reviewed and countersigned the proposal

## Procedure

### STEP 1: Invoke Blanket Auditor
Spawn `blanket-auditor` subagent with the proposed modification.
If verdict is `rejected`: STOP. Log to smp_level2_proposals.jsonl and notify human.
If verdict is `conditional`: address all conditions first, re-audit.

### STEP 2: Create Isolated Worktree
```bash
git worktree add /tmp/vitruvius-smp2-TIMESTAMP -b vitruvius/smp2/MODIFICATION_ID
```

### STEP 3: Execute in Worktree (via approach-executor)
Apply the structural modification in the isolated worktree.

### STEP 4: Full Validation Suite
- Run all regression tests from Section 13.2
- Run blanket-auditor again on the result
- Run constitutional prior evaluation
- Run anti-optimization-trap check

### STEP 5: Resolution
If all pass: merge to main, update smp_state.json, log to smp_modifications.jsonl
If any fail: rollback, downgrade to proposal status, notify human

### STEP 6: Post-Merge
Update MEMORY.md with what changed and why.
