---
name: architecture-review
description: Validates an architecture document before implementation begins. Dispatches architecture-reviewer agent. Hard gate — implementation cannot start until this passes.
---

# Forge — Architecture Review Skill

**Announce at start:** "I'm using the Architecture Review skill to validate the design."

<HARD-GATE>
Implementation CANNOT begin until this review passes and the user explicitly approves. A design that hasn't been reviewed will generate implementation bugs that are far more expensive to fix.
</HARD-GATE>

---

## Self-Review Checklist (run before dispatching agent)

Before the architecture-reviewer agent runs, perform a quick self-check:

- [ ] Document has at least one Mermaid diagram
- [ ] No `[TODO]`, `[TBD]`, or `[placeholder]` left unfilled
- [ ] Requirements section matches the approved product-owner output
- [ ] Out-of-scope section is explicit
- [ ] Testing approach is specified
- [ ] All integration points are named (no "external service X")
- [ ] Domain considerations section populated (if healthcare/kafka/aws applies)

If any of these fail, return the doc to the architect for fixes before review.

---

## Dispatch Architecture Reviewer Agent

Send to `forge:architecture-reviewer`:

```
ARCHITECTURE DOC: [path]
REQUIREMENTS: [approved requirements summary]
DOMAIN: [detected domain signals]
```

---

## Review Dimensions

The architecture-reviewer evaluates:

**Completeness**
- Does the design address all requirements?
- Are edge cases and failure modes addressed?
- Is the testing approach adequate?

**Correctness**
- Is the data model consistent with the domain?
- Are the API contracts realistic and complete?
- Do the sequence diagrams reflect plausible real-world flows?

**Scalability**
- Will this design hold under expected load?
- Are there obvious bottlenecks?
- Is the data access pattern efficient?

**Reliability**
- What happens when each external dependency is unavailable?
- Are retry, timeout, and circuit breaker patterns addressed?
- Is there a DLQ or dead-letter strategy for event failures?

**Security**
- Is authentication and authorization addressed?
- Is PHI/PII handling explicit?
- Are secrets handled via environment variables?

**Simplicity**
- Is this the simplest design that satisfies the requirements?
- Are there unnecessary components or layers?
- YAGNI: are there speculative future-proofing decisions that should be removed?

---

## Review Output Format

```markdown
## Architecture Review

**Verdict:** [APPROVED / APPROVED_WITH_CONDITIONS / REQUIRES_REVISION]

### Findings

| Severity | Area | Finding | Suggested Fix |
|---|---|---|---|
| CRITICAL | Security | PHI not encrypted at rest | Add encryption spec to data model |
| IMPORTANT | Reliability | No retry strategy for Epic API calls | Add exponential backoff to integration spec |
| SUGGESTION | Simplicity | Separate cache layer may be premature | Consider adding caching only if perf testing shows need |

### Summary
[1-2 sentences on overall design quality]
```

---

## Gate Logic

| Verdict | Action |
|---|---|
| **APPROVED** | Present to user for confirmation, then route to `forge:logical-tasks` |
| **APPROVED_WITH_CONDITIONS** | List conditions, ask user to confirm they're acceptable, then proceed |
| **REQUIRES_REVISION** | Return to architect with specific revision requests. Re-review after changes. |

<HARD-GATE>
Do not invoke logical-tasks or implementation until the user has seen the review result and given explicit approval: "proceed" or equivalent.
</HARD-GATE>
