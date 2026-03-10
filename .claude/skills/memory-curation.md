---
name: memory-curation
description: >
  Manages MEMORY.md to stay under the 200-line effective limit.
  Curates entries by precision and recency. Archives stale traces.
  Run at session end, after hgm-persist.
---

# MEMORY.md Curation Protocol

## The 200-Line Constraint
Only the first 200 lines of MEMORY.md are loaded at session start.
Lines beyond 200 are invisible to the agent. Treat this as a hard limit.

## When to Run
- At session end (always)
- When MEMORY.md exceeds 180 lines (pre-emptive curation)
- When adding a new entry that would push over 200

## Entry Format
All entries must follow:
```
- [finding] (PE count: N, precision: X.XX, session: YYYY-MM-DD)
```

## Curation Procedure

### STEP 1: Count Lines
Read MEMORY.md, count lines.

### STEP 2: Identify Stale Entries
An entry is stale if:
- It references a session > 7 days ago AND precision < 0.5
- OR it has been superseded by a higher-precision entry on the same topic
- OR the module it references no longer exists

### STEP 3: Archive Stale Entries
Move stale entries to `.vitruvius/memory_archive/YYYY-MM.md`.
Maintain archive by month.

### STEP 4: Prioritize Remaining Entries
Sort by: `precision × recency_weight`
where `recency_weight = 1.0 / (1 + days_since_session)`

Keep the top entries that fit within 200 lines, leaving 20 lines of buffer for new entries.

### STEP 5: Write Curated MEMORY.md
Maintain section structure:
```
## VITRUVIUS State
## Architecture Learned
## Debugging Insights
## Development Velocity
## SMP Modifications
## Session Learnings
```

### STEP 6: Verify
Confirm line count ≤ 180 after curation.

## Entry Decay Rule
Every entry loses 0.01 precision per session it is NOT referenced.
When precision drops below 0.2: auto-archive without replacement.
