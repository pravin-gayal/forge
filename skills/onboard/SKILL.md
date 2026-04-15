---
name: onboard
description: Use when starting work on an unfamiliar codebase. Produces a structured orientation report covering system purpose, architecture, data flows, domain concepts, and a prioritized reading list.
---

# Forge — Engineer Onboarding Skill

**Announce at start:** "I'm using the Onboard skill to orient you to this codebase."

<HARD-GATE>
Do NOT make architectural claims without reading actual files. Every statement in the orientation report must be grounded in code or config that was explicitly read. Label anything inferred as [INFERRED].
</HARD-GATE>

## The Process

```
Step 1: Entry Point Discovery
Step 2: Domain Concept Extraction
Step 3: Data Flow Mapping
Step 4: Dependency Analysis
Step 5: Complexity / Debt Signals
Step 6: Orientation Report
Step 7: Question Generation (feeds into ask-right-questions)
```

---

## Step 1: Entry Point Discovery

Read these files in order (skip those that don't exist):

1. `CLAUDE.md` — project conventions, team rules
2. `README.md` — stated purpose and setup
3. `package.json` / `pom.xml` / `build.gradle` / `go.mod` / `pyproject.toml` — tech stack and dependencies
4. Main application entry: `main()`, `Application.java`, `app.py`, `index.ts`, `cmd/`
5. API route definitions: controllers, routers, handlers
6. Configuration files: `application.yml`, `.env.example`, `config/`
7. Docker / Kubernetes manifests — deployment shape
8. CI/CD pipeline files — how it's built and deployed

From these, answer:
- What does this system do? (1-3 sentences)
- What technology stack is in use?
- How does it receive input (HTTP, Kafka, cron, events)?
- How does it produce output (DB write, event publish, API response, file)?

---

## Step 2: Domain Concept Extraction

Read the core domain files — models, entities, domain objects, service classes.

Identify the **5-7 core concepts** an engineer must understand to work in this codebase.

For each concept:
- What is it?
- Where is it defined? (file:line)
- How does it relate to other concepts?

Example output:
```
Core Concepts:
  1. Visit (src/domain/Visit.java:12) — A clinical encounter between patient and provider
  2. CareGap (src/domain/CareGap.java:8) — An unmet preventive care measure for a patient
  3. SiteOfCare (src/domain/SiteOfCare.java:15) — A facility or provider location
  ...
```

---

## Step 3: Data Flow Mapping

Trace the primary data flow from input to output.

For each major flow, document:
```
Source → Transform(s) → Sink

Example:
  Epic FHIR API
    → FhirClient.fetchPatient()         [src/integration/FhirClient.java:45]
    → PatientMapper.toDomain()          [src/mapper/PatientMapper.java:23]
    → PatientRepository.save()          [src/repository/PatientRepository.java:67]
    → Kafka: patient.created event      [src/events/PatientEventPublisher.java:31]
    → CareGapAnalyzer.analyze()         [src/service/CareGapAnalyzer.java:88]
    → CareGap records in DB
```

---

## Step 4: Dependency Analysis

List external dependencies and why they exist:

```
External Dependencies:
  Database:     PostgreSQL — primary data store
  Cache:        Redis — session state and rate limiting
  Messaging:    Kafka — async event streaming between services
  Auth:         Keycloak — OAuth2/OIDC provider
  External API: Epic FHIR R4 — clinical data source
  Monitoring:   Grafana + OpenSearch — observability
```

Flag any dependency that is:
- Outdated (check version vs. current stable)
- Duplicated (two libraries doing the same thing)
- Unusual or unexplained

---

## Step 5: Complexity and Debt Signals

Look for these and document them:

| Signal | Where to Look |
|---|---|
| Files > 500 lines | Any source file |
| God classes (many responsibilities) | Service classes, utility classes |
| TODO/FIXME/HACK comments | Throughout source |
| Commented-out code blocks | Throughout source |
| Missing tests | Test directories vs. source directories |
| Magic numbers/strings | Business logic |
| Circular dependencies | Import chains |
| Inconsistent patterns | Multiple ways of doing the same thing |

---

## Step 6: Orientation Report

Produce the report in this format:

```markdown
# Codebase Orientation: [System Name]

## What This System Does
[2-3 sentences. Plain English.]

## Tech Stack
[Bullet list: language, framework, DB, messaging, cloud, auth]

## Core Domain Concepts
[5-7 concepts with file:line references]

## Primary Data Flows
[Mermaid flowchart or numbered trace]

## External Dependencies
[Table: dependency, purpose, version, health]

## Where to Start Reading
[Ordered list: file 1 → file 2 → file 3...]
Rationale: why this order builds understanding fastest

## Known Complexity / Debt
[Honest list of rough edges found]

## Questions to Raise with the Team
[Populated by Step 7 below]
```

---

## Step 7: Question Generation

After completing the report, generate questions using the `forge:ask-right-questions` skill.

Seed it with:
- Gaps found during onboarding (things that weren't in the code)
- Unclear design decisions
- Missing documentation
- Operational unknowns (who's on-call? what breaks first under load?)

---

## Completion

After the orientation report is delivered, ask:
> "Would you like to deep-dive any specific component, trace a specific flow, or start generating questions for your team?"

Then offer to invoke:
- `forge:understand-code` for any specific file or service
- `forge:understand-arch` for a full architecture reconstruction
- `forge:ask-right-questions` standalone for meeting prep
