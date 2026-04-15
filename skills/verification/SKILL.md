---
name: verification
description: Validates that all acceptance criteria from the task spec are met with fresh execution evidence. Dispatches test-automator for coverage gaps. No completion without proof.
---

# Forge — Verification Skill

**Announce at start:** "I'm using the Verification skill to validate acceptance criteria."

<HARD-GATE>
Verification requires fresh execution evidence — commands run in this session, after the current implementation. Prior run results, agent self-reports, or code inspection do not count as verification.
</HARD-GATE>

---

## Step 1: Collect Acceptance Criteria

From the task specs (produced by `forge:logical-tasks`), collect all acceptance criteria across all tasks.

Group by:
- Functional criteria (the feature does X)
- Non-functional criteria (performance, latency, throughput)
- Security criteria (auth enforced, PHI not logged)
- Integration criteria (downstream system receives expected events/calls)

---

## Step 2: For Each Criterion — Identify the Proof Command

For each acceptance criterion, identify the exact command that proves it:

| Criterion | Proof Command |
|---|---|
| "POST /visits returns 201 with created resource" | `curl -X POST http://localhost:8080/api/v1/visits -d '...' -H 'Authorization: Bearer ...'` |
| "Duplicate events are processed only once" | Run consumer test twice with same event ID, assert DB count = 1 |
| "Visit migration adds visit_occurrence table" | `SELECT count(*) FROM information_schema.tables WHERE table_name = 'visit_occurrence'` |
| "PHI not logged" | Grep test output for patient identifiers |
| "Response time < 200ms at p99" | Load test or profiling output |

---

## Step 3: Run Proof Commands

Execute each proof command fresh. Record the actual output.

For tests specifically:
```bash
# Run the test suite — show full output
./mvnw test -Dtest=VisitServiceIntegrationTest
# OR
pytest tests/integration/test_visit_service.py -v
# OR
npm test -- --testPathPattern=visit
```

---

## Step 4: Dispatch Test-Automator for Coverage Gaps

If any acceptance criterion lacks a test:

Dispatch `forge:test-automator` with:
```
MISSING COVERAGE: [list of uncovered criteria]
TESTING APPROACH: [from architecture doc]
FILE CONTEXT: [relevant source files]
```

---

## Step 5: Verification Report

```markdown
## Verification Report

### Acceptance Criteria Status

| Criterion | Status | Evidence |
|---|---|---|
| POST /visits returns 201 | PASSED | curl output: HTTP 201, body: {visit_id: 42, ...} |
| Duplicate events handled | PASSED | Test output: VisitIdempotencyTest: 1 PASSED |
| PHI not in logs | PASSED | grep found 0 matches for patient_id in test logs |
| Response < 200ms | PENDING | Load test not yet run |

### Overall Status
[ALL_PASSED / PARTIAL / FAILED]

### Gaps
[Any criteria not verifiable or failing]
```

---

## Gate Logic

| Status | Action |
|---|---|
| **ALL_PASSED** | Confirm to user. Work is done. Prompt for push. |
| **PARTIAL** | Flag unverified criteria. Ask user: fix now or defer? |
| **FAILED** | Return to implementation with specific failure details. Re-verify after fix. |
