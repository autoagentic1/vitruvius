---
name: anti-optimization-trap
description: >
  Session-boundary check for proxy optimization (Goodhart's Law).
  Activates at session end if SMP modifications were made.
  Detects when targeted metrics improve while held-out metrics decline.
---

# Anti-Optimization Trap Protocol

Run this skill at session boundaries when SMP Level 0 or Level 1 modifications were made in the current session.

## The Core Insight
**Good self-improvement generalizes. If only the things you touched got better, you're gaming the metric.**

## Trigger Conditions
- At least one SMP modification was applied in this session (check `.vitruvius/smp_modifications.jsonl`)
- Constitutional prior score was evaluated at least once

## Procedure

### STEP 1: Identify Targeted vs Held-Out Modules
From `.vitruvius/smp_modifications.jsonl` (current session):
- Extract: which files/modules were touched by recent modifications
- Define **targeted set**: modules directly modified
- Define **held-out set**: modules NOT modified (sample at least 3 if available)

### STEP 2: Score Targeted Modules
For each targeted module:
- Run tests specific to that module
- Evaluate constitutional prior dimensions relevant to it
- Record: `targeted_score = weighted_average(dimension_scores)`

### STEP 3: Score Held-Out Modules
For each held-out module:
- Run tests specific to that module
- Evaluate same constitutional prior dimensions
- Record: `heldout_score = weighted_average(dimension_scores)`

### STEP 4: Detect Proxy Optimization
```
FLAG if:
  targeted_score_delta > +0.05  (targeted improved significantly)
  AND heldout_score_delta < -0.02  (held-out declined)
  AND |targeted_score_delta - heldout_score_delta| > 0.05  (divergence)
```

### STEP 5: If FLAG Raised
1. Log warning to `.vitruvius/smp_modifications.jsonl`:
   ```json
   {"event": "proxy_optimization_detected", "targeted_delta": X, "heldout_delta": Y}
   ```
2. Trigger FAL-06 retrospective: read last 10 bifurcation resolutions to identify divergent modifications
3. For each flagged modification:
   - Identify the commit that applied it
   - Evaluate whether rolling back improves held-out score
   - If rollback improves held-out: log proposal for human review (SMP Level 3 required to roll back behavioral changes)
4. Update MEMORY.md: "WARNING: Proxy optimization detected in session [DATE]. Modifications to [X] may be Goodharting. Review [commit]."

### STEP 6: If No Flag
Log to MEMORY.md: "Anti-optimization check passed. [N] targeted, [M] held-out. Scores generalized."

## Blanket
This skill uses: Read, Bash (test runner), Grep, Glob
Does not modify code — only reads and reports.
