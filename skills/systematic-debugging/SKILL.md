---
name: systematic-debugging
description: Root cause investigation for bugs, production incidents, and unexpected behavior. Dispatches debugger agent. Scientific method — hypothesize, test, confirm. Never guess.
---

# Forge — Systematic Debugging Skill

**Announce at start:** "I'm using the Systematic Debugging skill to investigate this issue."

<HARD-GATE>
Never apply a fix without first confirming the root cause. A fix without root cause analysis is a guess. Guesses often fix the symptom while the cause remains.
</HARD-GATE>

---

## The Debugging Protocol

```
Observe → Reproduce → Hypothesize → Test Hypothesis → Confirm Root Cause → Fix → Verify Fix
```

Never skip steps. Never jump to fix before root cause is confirmed.

---

## Step 1: Observation

Collect all available signals:

- **Error message** — exact text, stack trace, error code
- **When** — first occurrence, frequency, pattern (every time? under load? specific input?)
- **Where** — which environment (prod, staging, local), which component, which endpoint
- **Context** — what changed recently? (deployment, config change, data change, traffic spike)
- **Impact** — how many users/requests affected? Is data corrupted or just unavailable?

---

## Step 2: Reproduce

Find the minimal reproduction case:

```
Can you reproduce it locally?
  Yes → reproduce it, confirm it → proceed to hypothesis
  No → is it environment-specific? data-specific? timing-specific?
       Isolate the variable that makes it happen vs. not happen.
```

A bug you can reproduce is 80% solved.

---

## Step 3: Hypothesis Formation

Based on observation and reproduction, form 2-3 specific hypotheses:

```
Hypothesis 1: The visit_date field accepts NULL but the query assumes NOT NULL → NPE at line 45
Hypothesis 2: The Kafka consumer is processing the same event twice due to missing idempotency key check
Hypothesis 3: The Redis cache TTL expired causing a cold DB query that exceeds the connection pool limit
```

Rank by likelihood. Test most likely first.

---

## Step 4: Test Each Hypothesis

For each hypothesis, define the exact test:

```
H1 Test: Set a breakpoint at VisitService.java:45, send request with null visit_date, observe exception
H2 Test: Send same event twice, check DB for duplicate rows
H3 Test: Check Redis TTL setting vs. query execution time in slow query log
```

Run the test. Record the result. Does it confirm or eliminate the hypothesis?

---

## Step 5: Domain-Specific Investigation

**Database Issues**
- Check slow query log for queries > 1s
- Check for missing indexes on filtered columns
- Check connection pool exhaustion (active connections vs pool size)
- Check for lock contention (long-running transactions)

**Kafka / Event Streaming Issues**
- Check consumer lag — is the consumer keeping up?
- Check for rebalancing events in consumer logs
- Check for poison messages causing repeated failures
- Check DLQ for messages that failed processing

**Spring Boot / Java Issues**
- Check for `@Transactional` on wrong layer (controller vs. service)
- Check for lazy loading exceptions outside transaction boundary
- Check for bean initialization order issues
- Check heap usage and GC logs for memory pressure

**API / Network Issues**
- Check for timeout mismatches (client timeout vs. server timeout)
- Check for connection pool exhaustion on HTTP clients
- Check for DNS resolution failures in containerized environments
- Check for certificate expiry on external API calls

**Healthcare / FHIR Issues**
- Check FHIR resource validation errors (invalid codes, missing required fields)
- Check OAuth token expiry / refresh failures
- Check Epic rate limiting responses (429 status)
- Check HL7 segment parsing for malformed messages

---

## Step 6: Root Cause Statement

Before fixing anything, write a clear root cause statement:

```
ROOT CAUSE: [Specific statement of what is wrong and why]

Evidence:
  - [Line of code or log entry that confirms it]
  - [Test result that demonstrates the behavior]

Impact:
  - [What behavior this causes for users/systems]
  - [Is any data corrupted or lost?]

Fix:
  - [Specific change needed]
  - [Test to verify the fix works]
  - [Test to confirm the bug is not present after fix]
```

---

## Step 7: Fix and Verify

Apply the minimal fix. Then:

1. Confirm the reproduction case no longer reproduces
2. Run the full test suite — confirm no regressions
3. If data was corrupted: assess and document the data remediation needed

---

## Agent Status Reports

When dispatching `forge:debugger`:

| Status | Meaning |
|---|---|
| `ROOT_CAUSE_FOUND` | Root cause identified, ready to fix |
| `ROOT_CAUSE_FOUND_WITH_FIX` | Root cause + fix implemented + verified |
| `NEEDS_MORE_INFO` | Reproduction case needed, or more log data required |
| `BLOCKED` | Cannot proceed without access/permissions/environment |

---

## Anti-Patterns — These Are Not Debugging

- Shotgun debugging: changing multiple things at once and seeing if it helps
- Fixing symptoms: suppressing the exception without finding why it's thrown
- Assuming it was "a one-time thing": if it happened once, it will happen again
- Skipping reproduction: "I think I know what it is" — reproduce it first
- Ignoring evidence: confirming the hypothesis you already believed
