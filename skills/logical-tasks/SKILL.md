---
name: logical-tasks
description: Decomposes an approved architecture into discrete, implementable task specs with contracts, acceptance criteria, and a dependency DAG for parallel dispatch.
---

# Forge — Logical Tasks Skill

**Announce at start:** "I'm using the Logical Tasks skill to decompose the architecture into implementation tasks."

<HARD-GATE>
Task specs define WHAT to build — contracts and acceptance criteria. They do NOT specify HOW to implement. The implementing agent decides implementation details. Never write implementation code in a task spec.
</HARD-GATE>

---

## Prerequisites

- Approved architecture document (from `forge:architecture-review`)
- Approved requirements summary (from `forge:product-owner`)

---

## Task Spec Format

Each task follows this structure:

```markdown
## Task N: [Name]

**Why:** [One sentence — why this task exists, architectural rationale]

**Assigned Agent:** [agent name — from implementation skill selection rules]

**Files:**
- Create: [exact file paths]
- Modify: [exact file paths]
- Read (context): [files to read but not modify]

**Contract:**
[Interface signatures, API schemas, event schemas, DB table definitions]
[No implementation bodies — signatures and shapes only]

Example:
  interface PatientService {
    Patient findById(Long id);
    Patient create(CreatePatientRequest request);
  }

**Acceptance Criteria:**
- [ ] [Specific, testable criterion 1]
- [ ] [Specific, testable criterion 2]
- [ ] [All existing tests still pass]
- [ ] [New tests cover happy path and primary error path]

**Constraints:**
- [Tech constraints: must use existing X, cannot introduce Y]
- [Security: any PHI/auth requirements]
- [Performance: latency/throughput if relevant]

**Dependencies:** [Task numbers this task depends on, or "none"]
```

---

## Dependency Analysis

After defining all tasks, analyze dependencies to build a DAG:

```mermaid
graph LR
    T1[Task 1: DB Migration] --> T2[Task 2: Entity Classes]
    T1 --> T3[Task 3: Repository Layer]
    T2 --> T4[Task 4: Service Layer]
    T3 --> T4
    T4 --> T5[Task 5: API Controller]
    T1 --> T6[Task 6: Kafka Consumer]
    T5 --> T7[Task 7: Integration Tests]
    T6 --> T7
```

Label parallel batches:
```
Batch 1 (parallel): Task 1, Task 6        — no dependencies
Batch 2 (parallel): Task 2, Task 3        — depend only on Task 1
Batch 3 (sequential): Task 4              — depends on Task 2 + Task 3
Batch 4 (sequential): Task 5              — depends on Task 4
Batch 5 (after all): Task 7              — integration tests, depends on all
```

---

## Agent Selection Pre-Assignment

For each task, pre-assign the most appropriate agent based on file patterns:

| File Pattern / Signal | Agent |
|---|---|
| `*.java` + Spring | `spring-boot-engineer` |
| `*.py` + FastAPI | `python-fastapi-developer` |
| `*.go` / `go.mod` | `golang-developer` |
| `*.ts` + Express/Nest | `nodejs-developer` |
| `*.tsx` + React | `react-developer` |
| Kafka references | `kafka-engineer` |
| SQL migrations | `sql-developer` |
| ETL / Spark / Airflow | `data-pipeline-engineer` |
| `*.tf` / Terraform | `terraform-engineer` |
| Dockerfile / Compose | `docker-engineer` |
| K8s YAML / Helm | `kubernetes-engineer` |
| AWS SDK / CDK / SAM | `aws-engineer` |
| FHIR / HL7 / Epic | `spring-boot-engineer` + healthcare domain |
| Test files | `test-automator` |

---

## Output: Task Plan

Present the complete task plan to the user:

```
Task Plan — [Feature Name]

Architecture doc: docs/arch/YYYY-MM-DD-<topic>.md

Batch 1 (parallel dispatch):
  Task 1: [Name] → sql-developer
  Task 6: [Name] → kafka-engineer

Batch 2 (parallel, after Batch 1):
  Task 2: [Name] → spring-boot-engineer
  Task 3: [Name] → spring-boot-engineer

...

Total: N tasks across M batches
Estimated parallel savings: X tasks can run simultaneously

[Dependency DAG diagram]

Override any agent assignment? Approve plan to proceed? [y/n]
```

<HARD-GATE>
Do not invoke `forge:implementation` until the user approves the task plan.
</HARD-GATE>
