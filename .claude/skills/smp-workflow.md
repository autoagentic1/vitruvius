---
name: smp-workflow
description: >
  Self-Modification Protocol workflow. Activates when a persistent
  prediction error (PE persistence > 3, precision > 0.6) suggests
  that a skill, parameter, or behavioral pattern should be updated.
---

# SMP Workflow (Self-Modification Protocol)

## When to Activate
- A PE has persisted > 3 times with precision_weighted_magnitude > 0.6
- A strategy in `.vitruvius/model/L2_behavioral/strategy_library.json` shows repeated failures
- The precision table has drifted significantly from defaults without evidence
- A skill is consistently producing unhelpful outcomes

## Level 0: Parameter Modification (automatic)

### Targets: precision.json, τ, benchmark_targets.json

**Procedure:**
1. Read current value from `.vitruvius/precision.json`
2. Identify the PE evidence chain in `.vitruvius/prediction_errors/`
3. Compute adjustment:
   - If signal was MORE reliable than expected: increase precision by 0.05 (max 0.98)
   - If signal was LESS reliable than expected: decrease by 0.05 (min 0.1)
4. Log the change to `.vitruvius/smp_modifications.jsonl`
5. Verify the change doesn't cascade (no downstream effects > 0.1)

**Exploration temperature τ adjustment:**
- τ increases when: avg L2 precision < 0.4, welfare trend declining, high novelty
- τ decreases when: high-precision strategies available, welfare trend improving
- Formula: `τ = clip(0.3 + (1 - avg_L2_precision) * 0.4 + novelty * 0.3, 0.1, 2.0)`
- Update in `.vitruvius/smp_state.json` under `exploration_temperature.current`

## Level 1: Behavioral Modification (automatic with threshold)

### Targets: .claude/skills/, MEMORY.md, L2 strategy library

**Threshold check (required before proceeding):**
```
pe.observation_count >= 3
AND pe.precision_weighted_magnitude >= 0.6
AND provenance chain exists
```

**Skill creation procedure:**
1. Identify the behavioral pattern that reduces the PE
2. Draft the skill in `.claude/skills/NEW_SKILL_NAME.md`
3. Verify the skill doesn't conflict with existing skills
4. Log to `.vitruvius/smp_modifications.jsonl`

**Skill modification procedure:**
1. Read the existing skill
2. Identify the specific heuristic that failed
3. Edit the skill with the correction AND the evidence that prompted it
4. Log change with PE reference

**MEMORY.md update procedure:**
1. Keep MEMORY.md under 200 lines (enforced limit)
2. Archive entries older than 7 sessions to `.vitruvius/memory_archive/`
3. New entries go at the TOP, format: `- [finding] (PE count: N, precision: X.XX)`

**Strategy library update:**
1. On skill success: increment `success_count`, increase `precision` by 0.02
2. On skill failure: increment `failure_count`, decrease `precision` by 0.05
3. If `failure_count / (success_count + failure_count) > 0.4`: archive skill

## Level 2+ Modification Request
If a Level 2+ modification is warranted:
1. Document the evidence in `.vitruvius/smp_level2_proposals.jsonl`
2. Write a summary to `.vitruvius/smp_review_required.md`
3. STOP and ask the human to review

## Post-Modification Verification (all levels)
After any SMP modification, run the anti-optimization-trap skill at session end.
