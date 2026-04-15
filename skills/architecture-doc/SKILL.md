---
name: architecture-doc
description: Use for medium and large tasks. Dispatches the architect agent to produce a formal architecture document with Mermaid diagrams. The doc becomes the authoritative design for all subsequent implementation.
---

# Forge — Architecture Doc Skill

**Announce at start:** "I'm using the Architecture Doc skill to design the solution."

<HARD-GATE>
Every architecture document MUST contain at least one Mermaid diagram. A text-only design is not complete.
</HARD-GATE>

---

## When to Use

- Medium task: new endpoint, schema change, new service integration
- Large task: new service, multi-component feature, cross-team impact
- When the product-owner skill routes here after requirements approval

**Skip this skill for:** trivial and small tasks — go directly to implementation.

---

## Process

### Step 1: Context Gathering

Before dispatching the architect agent, gather:

1. Read `CLAUDE.md` for project conventions and constraints
2. Read existing architecture docs in `docs/arch/` if present
3. Read the approved requirements summary from product-owner
4. Scan relevant existing code (the components this will interact with)
5. Check for domain signals (healthcare, kafka, aws) to activate domain-specific design considerations

### Step 2: Dispatch Architect Agent

Dispatch `forge:architect` with:

```
REQUIREMENTS: [approved requirements summary]
EXISTING ARCHITECTURE: [path to existing arch docs, or summary of what was found]
CODEBASE CONTEXT: [key files and patterns discovered in Step 1]
DOMAIN: [healthcare / kafka / aws / standard — based on detection]
OUTPUT PATH: docs/arch/YYYY-MM-DD-<topic>.md
```

### Step 3: Architecture Document Structure

The architect agent produces a document with these sections:

```markdown
# Architecture: [Feature/System Name]
Date: YYYY-MM-DD
Author: Pravin Gayal
Status: Draft → Under Review → Approved

## 1. Context
Why this change is needed. What problem it solves.
Business and technical drivers.

## 2. Requirements
Functional requirements (what it must do)
Non-functional requirements (performance, reliability, security, compliance)
Constraints (tech, team, timeline)

## 3. System Design

### Component Diagram [MERMAID REQUIRED]
```mermaid
graph TD
  ...
```

### Data Flow [MERMAID REQUIRED for non-trivial flows]
```mermaid
sequenceDiagram
  ...
```

### Data Model [MERMAID ER diagram if schema is involved]
```mermaid
erDiagram
  ...
```

## 4. Integration Points
External systems, APIs, events, databases touched.

## 5. Domain Considerations
[Healthcare: PHI handling, HIPAA, FHIR resources]
[Kafka: idempotency, DLQ, ordering]
[AWS: IAM, service limits, cost]

## 6. Testing Approach
Unit, integration, E2E strategy.
What Testcontainers setup is needed.
Key scenarios to cover.

## 7. Decisions and Trade-offs
Decision 1: [chose X over Y because Z]
Decision 2: ...

## 8. Out of Scope
Explicitly what this design does NOT address.

## 9. Open Questions
Unresolved items requiring input before implementation.
```

### Step 4: Auto-Route to Architecture Review

After the document is produced, automatically invoke `forge:architecture-review`.

Do not wait for user instruction — the review is mandatory before implementation proceeds.

---

## Architecture is Law

Once approved, the architecture document is the authoritative design:
- Implementer agents read it before writing any code
- Agents follow it; they do not improvise
- If an agent finds a conflict between the doc and reality, they report `ARCHITECTURE_ISSUE` — they do not resolve it unilaterally
- Changes to the architecture require a doc update and re-review

Output path convention: `docs/arch/YYYY-MM-DD-<short-topic>.md`
