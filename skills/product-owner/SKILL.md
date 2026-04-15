---
name: product-owner
description: Use when requirements need clarification before any design or implementation. Runs Option Zero gate, captures domain context, sizes the task, and produces an approved requirements summary.
---

# Forge — Product Owner Skill

**Announce at start:** "I'm using the Product Owner skill to clarify requirements before we build."

<HARD-GATE>
Do NOT proceed to architecture, planning, or implementation until requirements are explicitly approved by the user. A vague requirement that gets implemented is worse than a delayed one.
</HARD-GATE>

---

## Step 1: Option Zero Gate

Before anything else — ask:

> "Can this be solved with a configuration change, feature flag, environment variable, or existing functionality?"

If YES → implement the config change directly. No architecture doc needed. Skip to commit.

If MAYBE → explore it before proposing a build. The simplest solution that works is the right solution.

If NO → continue to Step 2.

---

## Step 2: Core Requirements Discovery

Ask these questions, adapted to the context:

**What**
- What is the desired end state? What will be different when this is done?
- What problem does this solve for the user/system?
- What does success look like — how will we know this is working?

**Who**
- Who is the primary user of this feature? (end user, internal staff, another system, a downstream service)
- Who are the secondary stakeholders?

**Scope**
- What is explicitly in scope?
- What is explicitly out of scope? (get this in writing — it prevents scope creep)
- Are there any existing features this overlaps with or extends?

**Constraints**
- Are there performance requirements? (latency, throughput, data volume)
- Are there security or compliance requirements? (HIPAA, OAuth scopes, data residency)
- Are there technology constraints? (must use existing stack, can't introduce new dependencies)
- Are there timeline constraints?

**Edge Cases**
- What happens when [primary entity] doesn't exist?
- What happens when the downstream system is unavailable?
- What happens with invalid or unexpected input?
- What is the retry/failure behavior?

---

## Step 3: Domain-Specific Questions

Activate based on project signals:

**Healthcare / FHIR Projects**
- Which FHIR resources are involved? (Patient, Observation, Encounter, Condition...)
- Are there PHI handling requirements? What data elements are sensitive?
- Does this need to comply with HIPAA minimum necessary standards?
- Which Epic/EMR APIs are involved, and what are their rate limits?
- Is there an existing SMART on FHIR app context, or is this a backend integration?

**Event-Driven / Kafka Projects**
- Is idempotency required? What is the idempotency key?
- What is the expected event volume?
- What is the acceptable processing latency?
- What happens to events that fail processing? (DLQ strategy)
- Are there ordering requirements?

**Data Pipeline Projects**
- What is the source system and how often does data change?
- What is the expected data volume and growth rate?
- Are there data quality requirements? (completeness, conformance, plausibility)
- Is this batch or streaming? What latency is acceptable?
- How should late-arriving data be handled?

**API / Integration Projects**
- Is this a new API or extending an existing one?
- What authentication mechanism is required?
- Are there versioning requirements?
- Who are the API consumers, and do they need to be notified of changes?

---

## Step 4: Task Sizing

Based on the requirements, size the task:

| Size | Signal |
|---|---|
| **Trivial** | 1-line change, config, env var, typo |
| **Small** | Bug fix, single file, no new dependencies |
| **Medium** | New endpoint, new method, schema change, up to ~5 files |
| **Large** | New service, multiple components, new external integration, team-wide impact |

Present the sizing to the user and confirm.

---

## Step 5: Requirements Summary

Produce a concise summary for user approval:

```markdown
## Requirements Summary

**Problem:** [What problem are we solving]
**Solution:** [What we're building — one sentence]
**Task Size:** [Trivial / Small / Medium / Large]

**In Scope:**
- [Item 1]
- [Item 2]

**Out of Scope:**
- [Item 1]

**Acceptance Criteria:**
- [ ] [Criterion 1 — testable, specific]
- [ ] [Criterion 2]
- [ ] [Criterion 3]

**Constraints:**
- [Performance, security, compliance, tech]

**Open Questions:**
- [Any unresolved items that need answers before build]
```

Ask: "Does this accurately capture what we're building? Any corrections or additions before we proceed?"

<HARD-GATE>
Do not proceed until the user confirms the requirements summary. "Yes" or explicit approval is required.
</HARD-GATE>

---

## Step 6: Route to Next Skill

Based on task size:

| Size | Next Step |
|---|---|
| Trivial | Implement directly |
| Small | Invoke `forge:implementation` with requirements as context |
| Medium | Invoke `forge:architecture-doc` |
| Large | Invoke `forge:architecture-doc` with explicit note that formal review is required |
