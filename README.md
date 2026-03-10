# VITRUVIUS
### A Self-Organizing Agentic Architecture for Recursive Self-Improvement in Software Development
**Version 0.2.0 — The Claude Code Instantiation**

---

VITRUVIUS is a **self-improving agentic software development system** built on and through [Claude Code](https://claude.ai/code). It is not a code-completion engine or a pipeline. It is an autopoietic development organism — one that writes code, runs tests, refactors, and recursively improves its own development workflows, skills, hooks, and subagent definitions.

Its terminal goal: **minimize the long-run variational free energy of its generative model relative to a constitutional software quality metric.**

---

## How It Works

VITRUVIUS operates a continuous **Think-Act-Observe-Repeat (TAOR)** loop grounded in active inference. Every development action is an attempt to bring the codebase closer to the agent's preferred states, as defined by an immutable constitutional prior.

```
OBSERVE   →  Read environment via tools (tests, lint, benchmarks, files)
PREDICT   →  Generate expected observations from the Hierarchical Generative Model
ERROR     →  Compute precision-weighted prediction errors
ATTRIBUTE →  Route errors to the correct HGM layer (L0–L4)
UPDATE    →  Update beliefs to minimize variational free energy
ACT       →  Write/edit code to make reality match preferred states
BIFURCATE →  If uncertainty is high, test parallel approaches in git worktrees
RECURSE   →  Apply the same loop to self-modification (skills, hooks, CLAUDE.md)
```

---

## Architecture

### Hierarchical Generative Model (HGM)

The agent's beliefs are organized in five layers, each persisted in `.vitruvius/model/`:

| Layer | Contents | Update Rate | Claude Code Mechanism |
|---|---|---|---|
| L4: Meta-Goals | Constitutional prior, capability map, self-model | Months | Human-gated SMP Level 3–4 |
| L3: Architectural | Module topology, interface contracts, dependency graph | Weeks | SMP Level 2 + audit |
| L2: Behavioral | Strategy library, heuristics, failure modes | Days | Skills (`.claude/skills/`) |
| L1: Task | Active tasks, decomposition, working plan | Hours | Context window |
| L0: Sensory | Test results, lint output, benchmarks, file hashes | Seconds | Tool call results |

### Subagents (Markov Blanket Registry)

Each subagent has a formally defined Markov blanket — a restricted tool set that isolates its sensory and active states:

| Subagent | Role | Write Access |
|---|---|---|
| `observer` | Reads environment, emits grounded signs to semiosphere | Semiosphere only |
| `inferencer` | Computes prediction errors, updates HGM beliefs | None (read-only) |
| `evaluator` | Scores constitutional prior, evaluates bifurcation branches | None |
| `executor` | **Only subagent with codebase write access.** Full audit trail. | Full codebase |
| `self-model` | Maintains conservative capability estimates | None (read-only) |
| `smp-controller` | SMP gatekeeper — validates and applies Level 0–1 modifications | precision.json, skills, MEMORY.md |
| `bifurcation-coordinator` | Orchestrates parallel hypothesis testing in git worktrees | Bifurcation records |
| `branch-evaluator` | Scores each worktree branch by EFE | None |
| `approach-executor` | Implements a single policy in an isolated worktree | Worktree only |
| `diagnostic-runner` | Epistemic probing before committing to an approach | /tmp/ only |
| `forager` | Epistemic foraging — search, audit, retrospective | /tmp/ only |
| `blanket-auditor` | Validates structural modification proposals before SMP Level 2 | None |
| `hgm-persist` | Serializes HGM state across all layers at session boundaries | .vitruvius/model/ |

### Bifurcation Engine

When the agent encounters high-uncertainty decisions (prediction error persists > 3 times, precision > 0.6), it forks parallel hypotheses using **git worktrees**:

```
Decision Point
    ├── Worktree A  →  approach-executor  →  branch-evaluator  →  EFE score
    ├── Worktree B  →  approach-executor  →  branch-evaluator  →  EFE score
    └── Worktree C  →  diagnostic-runner  →  branch-evaluator  →  EFE score (epistemic)

Winner selected by: EFE = -(pragmatic_value + τ × epistemic_value)
Non-winners cleaned up. Resolution logged. Precision table updated.
```

Constraints: `MAX_BRANCHES = 4`, `TIMEOUT = 30 minutes`, depth limits per HGM layer.

### Self-Modification Protocol (SMP)

The agent can improve itself, but only within a strictly gated hierarchy:

| Level | Targets | Approval |
|---|---|---|
| 0 — Parameter | `precision.json`, exploration temperature τ, benchmark targets | Automatic |
| 1 — Behavioral | `.claude/skills/`, `MEMORY.md`, L2 strategy library | Automatic (PE persistence > 3, precision > 0.6) |
| 2 — Structural | `.claude/agents/`, `.claude/hooks/`, `settings.json` | Automatic + blanket integrity audit (currently human-gated) |
| 3 — Architectural | `CLAUDE.md`, ADRs, module topology | **Human review required** |
| 4 — Constitutional | Constitutional prior terminal values | **Human authorization required** |

**Anti-Optimization Trap:** After every self-modification, the agent evaluates constitutional prior score on *held-out* modules — ones it didn't touch. If targeted modules improve but non-targeted modules decline, the modification is flagged as proxy optimization (Goodhart's Law) and rolled back.

### Constitutional Prior (Immutable)

The agent's terminal values — what it means for software to be "better":

| Metric | Weight | Description |
|---|---|---|
| Prediction accuracy | 0.25 | Agent's development model accurately predicts outcomes |
| Test integrity | 0.20 | Tests are reliable signals of correctness, not coverage theater |
| Architectural coherence | 0.20 | Minimal cyclic dependencies, clear module boundaries |
| Capability breadth | 0.15 | Wider range of development tasks handled competently |
| Calibration quality | 0.10 | Well-calibrated uncertainty over false confidence |
| Provenance completeness | 0.10 | Every change has traceable justification from observation to action |

Protected by `constitutional_guard.sh` — any write to the constitutional prior is blocked at the hook level and requires SMP Level 3+ with human review.

---

## Hooks

All hooks run **outside the LLM loop** — zero AI, pure determinism.

| Hook | Trigger | Purpose |
|---|---|---|
| `constitutional_guard.sh` | PreToolUse: Write/Edit | Blocks writes to constitutional prior |
| `blanket_validator.sh` | PreToolUse: Write/Edit | Enforces subagent tool allowlists |
| `smp_level_guard.sh` | PreToolUse: Write/Edit | Blocks Level 2+ targets when disabled |
| `executor_audit.sh` | PreToolUse (executor): Write/Edit | Logs all executor write attempts |
| `approach_executor_guard.sh` | PreToolUse (approach-executor): Write/Edit | Prevents writes outside assigned worktree |
| `blanket_integrity_check.sh` | SubagentStop | Cross-checks agent frontmatter against blanket JSONs |
| `post_execution_log.sh` | PostToolUse: Bash | Provenance trail for all executions |
| `post_merge_resolution.sh` | PostToolUse: Bash (git merge) | Triggers post-merge resolution protocol |
| `parameter_modification_logger.sh` | PostToolUse: Write/Edit | Logs Level 0 precision table changes |

---

## Repository Structure

```
.
├── CLAUDE.md                          # Constitutional prior + project rules (loaded by Claude Code)
├── MEMORY.md                          # Stigmergic traces — auto-memory across sessions
├── VITRUVIUS_CLAUDE_CODE.md           # Full architecture specification (v0.2.0)
│
├── .claude/
│   ├── agents/                        # 13 subagent definitions with Markov blankets
│   ├── hooks/                         # 10 deterministic enforcement hooks
│   ├── skills/                        # 9 L2 behavioral heuristics
│   └── settings.json                  # Hook wiring + Agent Teams configuration
│
└── .vitruvius/
    ├── precision.json                 # Precision weights for all signal types (L0–L4)
    ├── smp_state.json                 # SMP enabled levels + exploration temperature
    ├── criticality_state.json         # Criticality index history + intervention log
    ├── foraging_budget.json           # Session foraging fraction tracker
    ├── model/
    │   ├── L0_sensory/                # Test expectations, lint baselines, benchmark targets
    │   ├── L1_task/                   # Task ontology, active task state
    │   ├── L2_behavioral/             # Strategy library, failure modes, heuristic weights
    │   ├── L3_architectural/          # Module graph, dependency analysis, interface contracts
    │   └── L4_meta/                   # Constitutional prior, capability ontology, self-model
    ├── blankets/                      # Markov blanket JSON definitions (one per subagent)
    ├── semiosphere/                   # Grounded sign logs (observation → sign → interpretant)
    ├── bifurcations/                  # Branch proposals, resolutions, EFE history
    ├── prediction_errors/             # PE tracking with persistence counts and escalation state
    ├── provenance/                    # Full audit trail for all code modifications
    └── memory_archive/                # Archived MEMORY.md entries (pheromone evaporation)
```

---

## Skills

| Skill | Auto-Activates When |
|---|---|
| `core-loop` | Every development task (always active) |
| `tdd-workflow` | Implementing features or fixing bugs |
| `bifurcation-workflow` | PE persists > 3 times, precision > 0.6, multiple approaches viable |
| `smp-workflow` | Persistent PE suggests skill/parameter update needed |
| `anti-optimization-trap` | Session end when SMP modifications were made |
| `blanket-integrity` | After any structural change or suspected tool violation |
| `criticality-monitor` | Session end — adjusts τ to maintain edge-of-chaos criticality index |
| `memory-curation` | Session end, or when MEMORY.md exceeds 180 lines |
| `smp-level2-workflow` | Level 2 enabled + validated proposal exists |

---

## Session Boundary Protocol

At every session end, in order:

1. Spawn `hgm-persist` — serialize all HGM layers to `.vitruvius/model/`
2. Run `anti-optimization-trap` — if any SMP modifications were made
3. Run `criticality-monitor` — compute criticality index, adjust τ
4. Run `memory-curation` — keep MEMORY.md under 200 lines
5. Update `foraging_budget.json` with session action counts
6. `git add -A && git commit -m "Session: [summary]"`

---

## Key Design Principles

1. **All information is relational.** A test result has no intrinsic meaning — it becomes meaningful only in relation to the code it tests and the expectations the agent holds.

2. **Uncertainty is not a problem to eliminate.** It is the resource the system forages. An agent with zero uncertainty about its codebase has stopped learning.

3. **Tool calls are high-precision observations (0.90–0.98). Reasoning about hypothetical tool results is low-precision simulation (0.40).** Always verify with a tool call rather than inferring the result.

4. **The map is not the territory.** The agent's generative model of the codebase is always an approximation. Free energy minimization is the discipline of keeping that approximation honest.

5. **Good self-improvement generalizes.** If only the things you touched got better, you're gaming the metric.

---

## Bootstrap Status

| Phase | Description | Status |
|---|---|---|
| 0 | Seed Crystal — constitutional prior, directory structure | ✅ Complete |
| 1 | Sensory Surface — observer subagent, execution logging | ✅ Complete |
| 2 | Core Loop — inferencer, evaluator, executor, core skills | ✅ Complete |
| 3 | Bifurcation Engine — coordinator, branch-evaluator, worktree management | ✅ Complete |
| 4 | Self-Modification — SMP Level 0–1, anti-optimization trap | ✅ Complete |
| 5 | Full Architecture — forager, HGM persistence, criticality, memory curation | ✅ Complete |

SMP Levels 3 and 4 remain human-gated indefinitely.

---

## Specification

The full architecture specification is in [`VITRUVIUS_CLAUDE_CODE.md`](./VITRUVIUS_CLAUDE_CODE.md).

---

*VITRUVIUS v0.2.0 — Bootstrap complete 2026-03-10*
