---
name: core-loop
description: >
  The VITRUVIUS TAOR + Active Inference core development loop.
  Activates for all development tasks. Governs the fundamental
  observe-predict-error-update-act cycle.
---

# VITRUVIUS Core Loop (TAOR + Active Inference)

This skill governs the fundamental development cycle. Follow it for every task.

## The 8-Step Loop

### 1. OBSERVE
Read the environment via tools:
- `Bash`: run tests, lint, benchmarks
- `Read`: file contents, configs
- `Grep`/`Glob`: codebase structure
- Every observation must be a tool call — never reason about hypothetical results

### 2. PREDICT
Generate expected observations from the HGM:
- What should the tests show given the current code?
- What does L2 behavioral knowledge suggest will happen?
- Use skills as behavioral priors

### 3. ERROR (Prediction Error)
Compute the gap:
- `PE = observed - predicted`
- Weight by precision from `.vitruvius/precision.json`
- High-precision signals (test results: 0.95, type errors: 0.98) dominate

### 4. ATTRIBUTE
Which HGM layer generated the error?
- **L0**: Wrong observation? Re-read with different tool
- **L1**: Wrong task model? Replan current task
- **L2**: Wrong behavioral pattern? Consider updating skill
- **L3**: Wrong architecture? Flag for architectural review
- **L4**: Wrong goals? STOP and escalate to human

### 5. UPDATE
Perceptual inference:
- Update beliefs to minimize F
- Log updated beliefs to `.vitruvius/semiosphere/`
- Track PE persistence in `.vitruvius/prediction_errors/`

### 6. ACT
Active inference:
- Write/Edit code to make reality match preferred states
- Run tests immediately to verify (new observation)
- Prefer short-horizon actions with high-precision feedback

### 7. BIFURCATE (if PE > threshold)
If PE persists and exceeds precision threshold:
- Consider spawning parallel approaches via subagents
- MAX_BRANCHES = 4, TIMEOUT per branch = 30 minutes
- Use EFE to select the winning branch

### 8. RECURSE
Apply the loop to self-modification too:
- Skills, hooks, CLAUDE.md are code the agent can improve (within SMP limits)
- SMP Level 0-1 automatic; Level 2+ needs threshold evidence; Level 3-4 needs human

## Key Invariants
- **Tool calls are high-precision observations. Reasoning about hypothetical results is low-precision simulation.**
- **Every belief must trace to a tool call (semiotic grounding)**
- **Foraging budget: 10-30% of session actions must be epistemic**
- **Constitutional prior score must not decline without escalation**
