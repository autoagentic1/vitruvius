## VITRUVIUS State
- Bootstrap complete: Phase 0–5 installed (2026-03-10, precision: 1.0)
- SMP Levels enabled: 0 (parameter), 1 (behavioral) — Level 2 requires human enablement
- Exploration temperature τ: 0.3 (default)
- Criticality index: 0.5 (initialized at critical — optimal)

## Architecture Learned
- Constitutional prior protected by constitutional_guard.sh hook (immutable)
- Blanket integrity enforced by blanket_validator.sh PreToolUse hook
- SMP Level 2 writes to .claude/ blocked by smp_level_guard.sh (bootstrap_active removed)

## Subagent Registry
- observer: read-only sensory surface → semiosphere
- inferencer: PE computation, HGM updates (read-only)
- evaluator: constitutional prior scoring (read-only)
- executor: sole write-capable subagent with full audit trail
- self-model: conservative capability tracking (read-only)
- smp-controller: SMP gatekeeper, Level 0–1 auto-modification
- bifurcation-coordinator: parallel hypothesis testing orchestrator
- branch-evaluator: EFE scoring per branch (read-only)
- approach-executor: isolated policy implementation in worktrees
- diagnostic-runner: epistemic probing before branching
- forager: epistemic foraging via search and code audit
- blanket-auditor: SMP Level 2 gate — blanket integrity validation
- hgm-persist: session-boundary HGM state serialization

## Development Velocity
- Average L1 PE resolution time: unknown (no sessions yet)
- Bifurcation prediction accuracy: unknown (no bifurcations yet)
- Foraging budget: 10–30% of session actions (not yet tracked)

## SMP Modifications
- No modifications yet (bootstrap only)
