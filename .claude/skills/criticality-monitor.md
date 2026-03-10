---
name: criticality-monitor
description: >
  Monitors VITRUVIUS criticality index — the balance between ordered
  exploitation and disordered exploration. Adjusts exploration temperature τ
  to keep the system at the edge of chaos (index ≈ 0.5).
---

# Criticality Index Monitor

Run this skill at session boundaries (after hgm-persist completes).

## Criticality Index Formula
```
criticality_index = 0.5 × branch_entropy + 0.5 × (1 - |pe_autocorrelation|)

where:
  branch_entropy = entropy of recent bifurcation resolutions
                   (uniform = 1.0, always-same = 0.0)
  pe_autocorrelation = autocorrelation of recent PEs at lag 10
                       (random = 0.0, persistent = 1.0)
```

## Interpretation
| Index | Status | Intervention |
|---|---|---|
| < 0.2 | Too ordered — stagnation | Increase τ by 0.1, trigger FAL-02 audit |
| 0.2–0.35 | Slightly ordered | Increase τ by 0.05 |
| 0.35–0.65 | **Critical — optimal** | No change |
| 0.65–0.8 | Slightly disordered | Decrease τ by 0.05 |
| > 0.8 | Too disordered — random | Decrease τ by 0.1, increase precision thresholds |

## Computation Procedure

### 1. Collect Bifurcation History
Read last 20 entries from `.vitruvius/bifurcations/`.
Extract: which branch was selected each time.
Compute: selection entropy (Shannon entropy over branch choices).

### 2. Collect PE History
Read last 20 entries from `.vitruvius/prediction_errors/`.
Extract: `precision_weighted_magnitude` time series.
Compute: autocorrelation at lag 10.

### 3. Compute Index
```
criticality_index = 0.5 × branch_entropy + 0.5 × (1 - |pe_autocorrelation|)
```

### 4. Apply Intervention if Needed
Update `.vitruvius/smp_state.json` `exploration_temperature.current` per table above.
Log intervention to `.vitruvius/criticality_state.json` history array.

### 5. Log State
Update `.vitruvius/criticality_state.json`:
```json
{
  "current_index": 0.5,
  "status": "critical",
  "history": [{"timestamp": "...", "index": 0.5, "τ_applied": 0.3}]
}
```

## Invariant
τ is always clipped to [0.1, 2.0].
If τ > 2.0 for 3+ consecutive sessions: flag for human review (exploration runaway).
