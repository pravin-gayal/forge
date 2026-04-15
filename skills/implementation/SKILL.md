---
name: implementation
description: Executes approved task plan through specialized subagents. Analyzes dependencies for parallel dispatch, forwards context between dependent tasks, runs checkpoints after each batch.
---

# Forge — Implementation Skill

**Announce at start:** "I'm using the Implementation skill to execute the task plan."

<HARD-GATE>
NEVER auto-start subagents. Always present the dispatch plan and wait for explicit user confirmation before executing ANY task. A plan the user hasn't seen is a surprise they don't want.
</HARD-GATE>

---

## Step 1: Branch Setup (BEFORE any code work)

<HARD-GATE>
Branch setup MUST happen before any subagent is dispatched or any code is written.
</HARD-GATE>

```bash
git branch --show-current
```

- If on `main`/`master`/`develop`: pull latest → create feature branch
  ```bash
  git pull origin develop
  git checkout -b feature/<ticket>-<short-description>
  ```
- If already on a feature branch: verify it's up to date, continue

Confirm to user: "Created branch `feature/<name>` from latest `develop`. Ready to proceed."

---

## Step 2: Dispatch Plan Presentation

Present before any work:

```
Ready to execute: [Feature Name]
Architecture doc: [path]

Batch 1 (parallel):
  Task 1: [Name] → sql-developer
  Task 4: [Name] → kafka-engineer

Batch 2 (parallel, after Batch 1):
  Task 2: [Name] → spring-boot-engineer
  Task 3: [Name] → spring-boot-engineer

Batch 3 (sequential):
  Task 5: [Name] → spring-boot-engineer

Batch 4 (after all):
  Task 6: [Name] → test-automator

Each agent will:
  - Read CLAUDE.md and the architecture doc
  - Implement only their assigned files
  - Follow Forge protocol (report DONE/BLOCKED/ARCHITECTURE_ISSUE)
  - Commit after completing their task

Override any agent assignment? Proceed? [y/n]
```

---

## Step 3: Subagent Dispatch Context

For each agent, provide exactly:

```
ARCHITECTURE DOC: [path to architecture doc]

YOUR TASK:
[Full task spec — why, files, contract, acceptance criteria, constraints]

TESTING APPROACH:
[Unit: [framework]. Integration: Testcontainers with [DB/Kafka/etc]. E2E: [if applicable]]

PRIOR TASK CONTEXT:
[Summaries from completed dependency tasks — see Context Forwarding below]
```

Do not duplicate the Forge protocol instructions — agents already have them.

---

## Context Forwarding

Agents cannot talk to each other. The coordinator bridges this gap.

After each agent reports DONE or DONE_WITH_CONCERNS, capture a **task output summary**:

| What to Capture | Example |
|---|---|
| Files created/modified | `Created: src/db/migration/V003__add_visits.sql` |
| Schemas / contracts | `Table visits: visit_id BIGINT PK, patient_id BIGINT FK→patients, visit_date TIMESTAMPTZ NOT NULL` |
| Interface signatures | `VisitRepository.findByPatientId(Long): List<Visit>` |
| API endpoints | `POST /api/v1/visits → 201, GET /api/v1/patients/{id}/visits → 200 (paginated)` |
| Config keys | `New key: app.visits.max-page-size=100 in application.yml` |
| Concerns flagged | `DONE_WITH_CONCERNS: visit_date allows NULL — architecture doc unclear` |

**What NOT to capture:** Full file contents, implementation details irrelevant to downstream tasks, test boilerplate.

Inject summaries into dependent tasks via `PRIOR TASK CONTEXT`:
```
Batch 1 → all summaries captured
Batch 2 tasks → receive Batch 1 summaries
Batch 3 tasks → receive Batch 1 + 2 summaries
Batch N → receives all prior summaries
```

---

## Step 4: Checkpoints

After each task or parallel batch:

1. **Build check** — does the code compile/build?
2. **Test check** — do all tests pass (existing + new)?
3. **Scope check** — did the agent only modify its assigned files?
4. **Convention check** — does the code follow CLAUDE.md and Forge rules?

### Checkpoint Failure Handling

| Failure | Action |
|---|---|
| Build fails | Agent attempts one fix; if fails, escalate to user |
| Tests fail | Agent attempts one fix; if fails, escalate to user |
| Scope violation | Stop; present out-of-scope changes to user for review |
| Convention violation | Agent corrects it |

Never silently skip a checkpoint.

---

## Step 5: Handling Agent Reports

| Status | Action |
|---|---|
| **DONE** | Capture output summary → run checkpoint → proceed if pass |
| **DONE_WITH_CONCERNS** | Capture summary (include concerns) → run checkpoint → flag concerns to user |
| **BLOCKED** | Stop pipeline → escalate to user with full blocker detail |
| **ARCHITECTURE_ISSUE** | Stop pipeline → present issue → ask user if architecture doc needs revision |

---

## Step 6: File Ownership Enforcement

No two agents may write to the same file in the same batch. If the task plan has a file conflict:

1. Flag it before dispatch
2. Resolve by making one task depend on the other (sequential, not parallel)
3. Never dispatch parallel agents to the same file — the last write wins and destroys earlier work

---

## Completion

After all batches pass checkpoints:

```
Implementation complete — N tasks executed.

Summary:
  Task 1: [brief] — DONE
  Task 2: [brief] — DONE
  Task 3: [brief] — DONE_WITH_CONCERNS (see: [concern])

Branch: feature/<name> — ready for your review.
Push when satisfied: git push -u origin feature/<name>

Invoking Code Review.
```

Then invoke `forge:code-review`.

---

## Key Principles

- **Never auto-start** — user confirmation before every batch
- **Architecture doc is law** — agents follow it, don't deviate
- **Escalate, don't improvise** — when blocked, stop and ask
- **Checkpoints catch drift** — verify after every batch
- **File ownership prevents conflicts** — no two agents write the same file in parallel
