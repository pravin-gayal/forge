# Forge — Verification Rules

## The Core Mandate

**No completion claim without fresh execution evidence.**

"It should work," "it looks right," "the tests passed before" — these are not evidence. Evidence is output from a command run in the current session, after the current change.

---

## The 5-Step Verification Process

Before claiming any task is complete:

1. **Identify** — what is the exact command that proves this works?
2. **Run** — execute it fresh, in full, right now
3. **Read** — read the complete output and exit code
4. **Verify** — does the output match the claim?
5. **Claim** — only now say "done"

---

## What Counts as Evidence

| Claim | Required Evidence |
|---|---|
| "The build passes" | Fresh `mvn test` / `gradle build` / `npm run build` output |
| "The tests pass" | Full test runner output with pass/fail counts |
| "The bug is fixed" | Test that fails before the fix, passes after |
| "The API works" | Actual HTTP response from a live or test call |
| "The migration ran" | Database state after migration, or migration tool output |
| "The pipeline runs" | Execution log showing data flowing through all stages |

---

## False Equivalencies — These Are NOT Evidence

- Linter passing ≠ build passing
- Build passing ≠ tests passing
- Tests passing ≠ requirements met
- Previous run passing ≠ current code passing
- Agent reporting "DONE" ≠ verified complete
- "I checked the code and it looks correct" ≠ ran the code

---

## Bug Fix Verification — The Red-Green Requirement

For every bug fix:

1. Write a test that **fails** with the bug present
2. Apply the fix
3. Confirm the test **passes**
4. Deliberately revert the fix — confirm the test **fails again**
5. Re-apply the fix

A test that only passes proves nothing if it would also pass with the bug. You must confirm it catches the defect.

---

## Forbidden Completion Language

These phrases in a completion report are red flags — they substitute confidence for evidence:

- "probably works"
- "should be fine"
- "seems correct"
- "I believe this will"
- "based on my analysis"
- "the logic looks right"

If you find yourself writing these, go run the code instead.

---

## Agent Completion Reports

When a subagent reports DONE, the coordinator must:

1. Check compilation/build passes
2. Check all tests pass (existing + new)
3. Check the agent only modified files in its assigned scope
4. Check output meets the acceptance criteria in the task spec

An agent's DONE report is a claim. The coordinator's checkpoint is the verification.
