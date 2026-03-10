---
name: bifurcation-workflow
description: >
  VITRUVIUS Bifurcation Engine workflow. Activates when the agent
  encounters a high-uncertainty decision point where PE > threshold
  and multiple approaches are viable. Governs parallel hypothesis testing.
---

# Bifurcation Workflow

Activate this skill when:
- A prediction error has persisted > 3 times at L1 or higher
- precision_weighted_PE > 0.6
- Multiple viable approaches exist with no clear winner
- Current task layer's characteristic timescale has elapsed without resolution

## Pre-Bifurcation Check
Before creating branches, ask:
1. Can a diagnostic probe (FAL-01 or FAL-02) resolve the uncertainty cheaply?
2. Is this actually an L1 PE or has it escalated to L2+?
3. Have we already bifurcated on this same decision point? (Check `.vitruvius/bifurcations/`)

If diagnostic can resolve it → use diagnostic-runner FIRST (epistemic foraging)
If it's an L2+ issue → escalate to architectural review before bifurcating

## Bifurcation Depth Limits
```
Layer | Max branches per point | Max depth
  L0  |          4             |    16
  L1  |          4             |     8
  L2  |          4             |     4
  L3  |          2             |     2
  L4  |    DO NOT BIFURCATE — escalate to human
```

## During Bifurcation
- Each branch gets its own git worktree: `git worktree add /tmp/vitruvius-wt-BRANCH_ID -b vitruvius/BRANCH_ID`
- Each branch is evaluated by branch-evaluator subagent
- Timeout: 30 minutes per branch (set a mental deadline)

## EFE-Based Selection
Select the branch with LOWEST EFE (most negative):
```
EFE = -(pragmatic_value + τ × epistemic_value)
```
- If epistemic value is very high on a "diagnostic" branch → prefer it even with lower pragmatic value
- τ (exploration temperature) from `.vitruvius/precision.json` (default 0.3)

## Post-Merge Resolution Protocol
After merging the winning branch:
1. Run full test suite
2. Compare actual results to branch-evaluator's predictions
3. Compute resolution_PE = |actual - predicted|
4. Update precision table:
   - prediction accurate (resolution_PE < 0.1): increase approach_type precision by 0.05
   - prediction wrong (resolution_PE > 0.3): decrease by 0.1, log failure mode
5. Log to `.vitruvius/bifurcations/BIFURCATION_ID.json`
6. Update MEMORY.md: "Learned: [approach] [improved/degraded] [metric] by [delta]"

## Cleanup
Always clean up non-selected worktrees:
```bash
git worktree remove /tmp/vitruvius-wt-BRANCH_ID --force
git branch -D vitruvius/BRANCH_ID
```
Verify no orphan worktrees: `git worktree list`
