---
name: ask-right-questions
description: Generates a prioritized list of questions to ask before building a feature, joining a team, starting a design, or entering a meeting. Distinguishes P1 (ask now) from P2 (ask this week) from P3 (figure out yourself).
---

# Forge — Ask Right Questions Skill

**Announce at start:** "I'm using the Ask Right Questions skill to generate your question list."

The difference between a senior engineer and a staff engineer is often the quality of questions asked *before* writing code. Bad assumptions compound. The right question in the right meeting saves weeks.

---

## Input Collection

First, establish context. Ask the user:

1. **Situation**: What are you about to do? (join a team, start a feature, enter a design review, onboard to a codebase, take over a service)
2. **What you already know**: What have you read or been told?
3. **What seems unclear or missing**: Any obvious gaps noticed?
4. **Audience**: Who will you be asking? (tech lead, product, data team, partner org, security team)

If codebase is available, scan it first using `forge:onboard` or `forge:understand-arch` signals — questions should be grounded in what the code reveals vs. conceals.

---

## Question Generation Framework

Generate questions across all relevant dimensions. Not every dimension applies to every situation — select the applicable ones.

---

### Technical Dimensions

**Architecture & Design**
- What are the known scalability limits of this system?
- What was the most significant architectural decision made, and why was that path chosen over alternatives?
- What would you design differently if starting today?
- Are there any components known to be fragile or in need of rewrite?
- Where is the biggest performance bottleneck?

**Data**
- Who owns the canonical version of [entity]?
- What is the source of truth for [data type]?
- Are there known data quality issues in [table/topic/feed]?
- What does the schema migration history look like — any risky past migrations?
- Is there any PII/PHI in the data stores, and how is it protected?

**Integration & Dependencies**
- Which external integrations are most brittle?
- What happens when [external system] is down?
- Are there any undocumented API contracts or implicit assumptions?
- How are breaking changes to external APIs handled?

**Testing & Quality**
- What is the test coverage story? Are integration tests running against real dependencies?
- What areas of the codebase are under-tested?
- How do you run the full test suite locally?
- What's the flaky test situation?

**Operations & Incidents**
- What has broken in production in the last 6 months?
- What is the on-call rotation, and what are the most common pages?
- What is the deployment process? How long does a deploy take?
- What is the rollback strategy?
- Where are the runbooks?

---

### Domain Dimensions

**Business Rules**
- What are the business rules that aren't obvious from the code?
- Are there regulatory or compliance constraints that affect this feature area?
- What are the edge cases the product team has already thought of?
- What is the explicitly-out-of-scope for this work?

**Healthcare / Regulated Domains (activate if applicable)**
- Which data elements are considered PHI, and what are the handling requirements?
- Has a HIPAA risk assessment been done for this feature area?
- What audit logging is required?
- How are data retention policies enforced?
- Is there a BAA with any of the third-party services this integrates with?

---

### Team & Process Dimensions

**Ownership**
- Who owns [component]? Who is the go-to person when something breaks?
- Are there any areas with no clear owner?
- Who needs to review changes to [critical area]?

**Conventions & Unwritten Rules**
- What conventions aren't in CLAUDE.md or the README?
- What past decisions would be easy to accidentally undo?
- Are there any pending migrations or refactors I should be aware of?
- What does "done" mean on this team?

**Stakeholders**
- Who are the downstream consumers of this feature?
- Who has the final say on the design?
- Who needs to be informed (not just consulted) when this ships?

---

## Output Format

Produce questions in three priority tiers:

```markdown
# Questions: [Context Description]

## P1 — Ask Before You Start
(These block progress if unanswered)

1. [Question] — *Why this matters: ...*
2. [Question] — *Why this matters: ...*
...

## P2 — Ask This Week
(Important context, but won't block day-1 work)

1. [Question] — *Why this matters: ...*
...

## P3 — Figure Out Yourself
(Can be discovered by reading code, docs, or git history)

1. [Question / where to look]
...

## Questions to Document Answers To
(These should be captured in CLAUDE.md or an architecture doc)
- [Question]
```

---

## After Delivery

- Offer to turn unanswered P1 questions into blockers in a task plan
- Offer to generate a meeting agenda from P1 + P2 questions
- If answers were provided during the session, offer to update CLAUDE.md or the architecture doc with the new knowledge
