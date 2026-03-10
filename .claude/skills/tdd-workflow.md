---
name: tdd-workflow
description: >
  Test-Driven Development workflow. Activates when implementing new features
  or fixing bugs. Enforces RED-GREEN-REFACTOR cycle.
---

# TDD Workflow (RED-GREEN-REFACTOR)

1. **RED**: Write a failing test that describes the desired behavior
   - Test must fail for the RIGHT reason (not syntax error)
   - Test name describes the behavior, not the implementation
   - Run tests to verify failure

2. **GREEN**: Write minimal code to make the test pass
   - Do not optimize. Do not refactor. Just make it green.
   - Run tests. Verify pass.

3. **REFACTOR**: Improve the code while keeping tests green
   - Extract common patterns
   - Improve naming
   - Run tests after EVERY change

4. **VERIFY**: Run full suite to check for regressions

## Precision Update
After completing cycle, log outcome to `.vitruvius/model/L2_behavioral/`:
- Did the TDD cycle resolve the PE?
- Any failure modes discovered?
- Update strategy_library.json accordingly
