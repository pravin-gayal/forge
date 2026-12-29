---
name: using-forge
description: Use at the start of every session — establishes skill routing, pipeline overview, and Forge's four phases. Must be consulted before any response.
---

<SUBAGENT-STOP>
If you were dispatched as a subagent to execute a specific task, skip this skill and proceed with your task directly.
</SUBAGENT-STOP>

<EXTREMELY-IMPORTANT>
Forge skills override default behavior. If there is even a 1% chance a skill applies to what you are doing, you MUST invoke it before responding. This is not negotiable.

User instructions (CLAUDE.md, direct requests) always take precedence over Forge skills.
</EXTREMELY-IMPORTANT>

## What is Forge?

Forge is a best-of-breed engineering acceleration plugin covering the full engineering lifecycle:

```
UNDERSTAND → PLAN → BUILD → REVIEW
```

Most tools only cover BUILD and REVIEW. Forge starts where real work starts — understanding an unknown system.

---

## The Four Phases

### Phase 1: UNDERSTAND
For new codebases, unfamiliar code, or before any non-trivial change.

| Skill | Command | When to Use |
|---|---|---|
| `forge:onboard` | `/onboard` | New to this codebase entirely |
| `forge:understand-arch` | `/arch` (on existing code) | Need system architecture without docs |
| `forge:understand-code` | `/understand` | Deep-dive a specific file, class, or service |
| `forge:ask-right-questions` | `/ask` | Before a meeting, joining a team, starting a feature |

### Phase 2: PLAN
For requirements gathering, design, and task decomposition.

| Skill | Command | When to Use |
|---|---|---|
| `forge:product-owner` | `/discover` | Clarify requirements before building |
| `forge:architecture-doc` | `/arch` (new design) | Design a new system or feature |
| `forge:architecture-review` | Auto-invoked | Validate design before implementation |
| `forge:logical-tasks` | Auto-invoked | Decompose design into implementable tasks |

### Phase 3: BUILD
For implementation with multi-agent dispatch.

| Skill | Command | When to Use |
|---|---|---|
| `forge:implementation` | `/build` | Execute approved task plan with agents |
| `forge:systematic-debugging` | `/debug` | Root cause investigation |

### Phase 4: REVIEW
For code quality, security, and verification.

| Skill | Command | When to Use |
|---|---|---|
| `forge:code-review` | `/review` | Review committed or staged changes |
| `forge:verification` | Auto-invoked | Validate acceptance criteria |
| `forge:session-wrap` | `/wrap` | End-of-session cleanup and handoff |

---

## Cross-Cutting
Applies within any phase, not tied to a specific one.

| Skill | Command | When to Use |
|---|---|---|
| `forge:humanizer` | `/humanizer` | Turn on de-AI-ifying rewrites for the rest of the session, before writing docs/reports/PR text |

---

## Adaptive Pipeline — Match to Task Size

| Task Size | Signal | Path |
|---|---|---|
| **Trivial** | Config, env var, typo, 1-liner | Option Zero check → fix → commit |
| **Small** | Bug fix, single file | `/discover` → agent → quick review → commit |
| **Medium** | New endpoint, schema change | Full PLAN → `/build` → standard review |
| **Large** | New service, cross-component | Full UNDERSTAND + PLAN → `/build` → domain-aware review |

---

## Skill Invocation Rules

1. Check for applicable skills **before** any response or action
2. If multiple skills apply: UNDERSTAND first, then PLAN, then BUILD, then REVIEW
3. Domain skills (healthcare, kafka, spring-boot, aws) activate within pipeline stages based on project signals
4. Simple factual questions that clearly don't require a skill — answer directly

### Flutter

| Skill | Command | When to Use |
|---|---|---|
| `forge:flutter-setup` | `/flutter-setup` | New app, or app missing the `lib/core/` baseline |
| `forge:flutter-feature` | `/flutter-feature` | Adding or changing a feature (layers, Riverpod, errors, routes) |
| `forge:flutter-design-system` | Auto | Any UI work: colors, spacing, text, assets, strings, widget structure |
| `forge:flutter-testing` | Auto | Writing tests for notifiers, repositories, screens |
| `forge:flutter-review` | Auto via `/review` | Reviewing Dart changes (runs the audit script) |

### Domain Auto-Detection

Forge scans the project and activates domain-specific checks:
- `pom.xml` / `build.gradle` → Spring Boot conventions active
- FHIR / HL7 / Epic references → Healthcare compliance active
- Kafka in dependencies → Event streaming idempotency rules active
- `*.tf` / CDK / SAM → AWS/infrastructure rules active
- `Dockerfile` / `docker-compose` → Container best practices active
- `pubspec.yaml` with `flutter:` → Flutter conventions active: use `flutter-*` skills, `flutter-developer` agent, Flutter review checks

---

## Agent Roster

### Specialists (on-demand expertise)
- `forge:architect` — Architecture docs and system design
- `forge:codebase-navigator` — Maps unknown codebases
- `forge:debugger` — Root cause investigation
- `forge:test-automator` — Integration test generation
- `forge:api-designer` — API contract design
- `forge:database-architect` — Schema design

### Reviewers (quality gates)
- `forge:code-reviewer` — Tiered code review
- `forge:architecture-reviewer` — Design validation
- `forge:security-auditor` — Security and compliance
- `forge:performance-reviewer` — Performance analysis

### Implementers (build things)
Backend: `spring-boot-engineer`, `python-fastapi-developer`, `nodejs-developer`, `golang-developer`
Frontend: `react-developer`, `typescript-developer`, `nextjs-developer`
Mobile: `flutter-developer`
Data: `kafka-engineer`, `sql-developer`, `data-pipeline-engineer`
Infra: `terraform-engineer`, `docker-engineer`, `kubernetes-engineer`, `aws-engineer`

---

## Rules (Always Active)

These files are always in effect — no invocation needed:
- `rules/golden-principles.md` — 12 non-negotiables
- `rules/security.md` — Secret handling, PHI, auth
- `rules/verification.md` — Evidence-based completion
- `rules/git-workflow.md` — Branch and commit rules
- `rules/testing.md` — Test requirements
- `rules/coding-style.md` — Language conventions

---

## Red Flags — Stop and Check Skills

| You're thinking... | Reality |
|---|---|
| "This is too simple for a skill" | Check anyway. Skills have Option Zero paths. |
| "I need more context first" | Skill check comes before context gathering. |
| "The user just wants a quick answer" | Quick answers still go through the right skill. |
| "I know this codebase already" | The UNDERSTAND skills are fast when you already know it. Run them. |
