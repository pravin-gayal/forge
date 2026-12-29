# Forge

**Engineering acceleration plugin for Claude Code.**

Forge covers the full engineering lifecycle — from understanding an unknown codebase on Day 1, through planning and building, to review and session handoff. It is the only plugin that starts where real work starts: understanding the system before touching it.

Built by [Pravin Gayal](https://github.com/pravin-gayal).

---

## The Four Phases

```
UNDERSTAND → PLAN → BUILD → REVIEW
```

Most tools only cover BUILD and REVIEW. Forge starts where real work starts.

```
Phase 1: UNDERSTAND    /onboard  /understand  /arch  /ask
Phase 2: PLAN          /discover  /plan
Phase 3: BUILD         /build  /debug
Phase 4: REVIEW        /review  /wrap
```

---

## Quick Start

```bash
/onboard          # New to this codebase? Start here.
/ask              # What questions should I ask before this feature?
/discover         # Clarify requirements before building
/plan             # Design + review + task decomposition
/build            # Execute task plan with agents
/review           # Code review (tiered, domain-aware)
/debug            # Root cause investigation
/wrap             # End-of-session handoff

# Flutter
/flutter-setup    # Production baseline for a new/existing Flutter app
/flutter-feature  # Build a feature: model → repository → Riverpod → screen → tests
```

---

## Plugin Structure

```
forge/
├── .claude-plugin/plugin.json     # Plugin manifest
│
├── rules/                         # Always-on principles (auto-loaded)
│   ├── golden-principles.md       # 12 non-negotiables
│   ├── security.md                # Secrets, PHI, auth, incident response
│   ├── verification.md            # Evidence-based completion
│   ├── git-workflow.md            # Branch, commit, never-push rules
│   ├── testing.md                 # Testcontainers-first, test pyramid
│   └── coding-style.md            # Language conventions
│
├── hooks/                         # Automated session guardrails
│   ├── hooks-settings.json        # Hook config (copy into settings.json)
│   ├── session-start.sh           # Injects using-forge at session start
│   ├── output-secret-filter.sh    # Masks secrets and PHI in tool output
│   ├── dart-format.sh             # Formats .dart files after each edit
│   ├── destructive-op-guard.sh    # Blocks git force-push, rm -rf, DROP TABLE
│   ├── security-auto-trigger.sh   # Escalates to security-auditor on risk signals
│   ├── rate-limiter.sh            # Prevents runaway MCP loops
│   └── work-tracker.sh            # Session continuity / handoff notes
│
├── skills/                        # Workflow pipelines (invoked via Skill tool)
│   ├── using-forge/               # Router and pipeline overview (session-injected)
│   ├── onboard/                   # Codebase orientation report
│   ├── understand-code/           # Layered code explanation (What/Why/How/Risks/Connections)
│   ├── understand-arch/           # Reverse-engineer architecture from code
│   ├── ask-right-questions/       # Prioritized question generation
│   ├── product-owner/             # Requirements discovery + Option Zero gate
│   ├── architecture-doc/          # Architecture design with Mermaid diagrams
│   ├── architecture-review/       # Design validation gate
│   ├── logical-tasks/             # Task decomposition with dependency DAG
│   ├── implementation/            # Parallel agent dispatch + context forwarding
│   ├── code-review/               # Tiered review (Tier 1/2/3, domain-aware)
│   ├── flutter-setup/             # Flutter baseline + verified templates/
│   ├── flutter-feature/           # Layers, Riverpod 3 rules, errors, navigation
│   ├── flutter-design-system/     # Tokens, theme, assets, l10n, widget rules
│   ├── flutter-testing/           # Notifier, repository, widget tests
│   ├── flutter-review/            # Flutter review checklist + scripts/flutter_audit.sh
│   ├── verification/              # Acceptance criteria validation with evidence
│   ├── systematic-debugging/      # Scientific root cause investigation
│   └── session-wrap/              # Session cleanup and handoff
│
├── agents/
│   ├── specialists/               # On-demand expertise
│   │   ├── architect.md           # Architecture documents + Mermaid diagrams
│   │   ├── codebase-navigator.md  # Maps unknown codebases
│   │   ├── debugger.md            # Root cause investigation
│   │   ├── test-automator.md      # Integration test generation
│   │   ├── api-designer.md        # REST + event API contracts
│   │   └── database-architect.md  # Schema design + migrations
│   ├── reviewers/                 # Quality gates
│   │   ├── code-reviewer.md       # Tiered code review
│   │   ├── architecture-reviewer.md
│   │   ├── security-auditor.md    # Security + PHI + compliance
│   │   └── performance-reviewer.md
│   └── implementers/              # Build things
│       ├── backend/
│       │   ├── spring-boot-engineer.md
│       │   ├── python-fastapi-developer.md
│       │   ├── golang-developer.md
│       │   └── nodejs-developer.md
│       ├── frontend/
│       │   └── react-developer.md
│       ├── mobile/
│       │   └── flutter-developer.md
│       ├── data/
│       │   ├── kafka-engineer.md
│       │   ├── sql-developer.md
│       │   └── data-pipeline-engineer.md
│       └── infra/
│           ├── terraform-engineer.md
│           ├── docker-engineer.md
│           ├── kubernetes-engineer.md
│           └── aws-engineer.md
│
└── commands/                      # Slash command entry points
    ├── onboard.md                 # /onboard
    ├── understand.md              # /understand
    ├── arch.md                    # /arch
    ├── discover.md                # /discover
    ├── plan.md                    # /plan
    ├── build.md                   # /build
    ├── review.md                  # /review
    ├── ask.md                     # /ask
    ├── debug.md                   # /debug
    ├── flutter-setup.md           # /flutter-setup
    ├── flutter-feature.md         # /flutter-feature
    └── wrap.md                    # /wrap
```

---

## Installation

### 1. Add to Claude Code settings

```bash
# In your Claude Code settings, add the plugin path
```

### 2. Activate Hooks

Copy the hooks block from `hooks/hooks-settings.json` into your `~/.claude/settings.json`. Replace `FORGE_PLUGIN_PATH` with the absolute path to this directory.

**Why separate?** Claude Code does not support a standalone `hooks.json` — hooks must be in `settings.json`. This is documented in `hooks-settings.json`.

### 3. Add Rules to Claude.md (Optional but Recommended)

Add to your project's `CLAUDE.md`:
```markdown
## Engineering Standards
This project uses Forge. Rules in forge/rules/ are active.
```

---

## Design Principles

### Pipeline Discipline
- Hard gates — nothing proceeds without explicit user approval
- Option Zero gate — check if config alone solves it before proposing a build
- Architecture doc is law — agents follow it, never improvise
- Context forwarding — structured output summaries passed between dependent agents
- Adaptive scaling — trivial tasks skip pipeline stages; large tasks use all of them

### Always-On Guardrails
- Rules layer — 6 principle files active in every session without invocation
- 6-event hook coverage — PreToolUse, PostToolUse, SessionStart, UserPromptSubmit, Stop, TaskCompleted
- Secret + PHI masking — all tool output filtered before Claude sees it
- Destructive op blocking — force-push, `rm -rf`, `DROP TABLE` intercepted at PreToolUse
- Security auto-trigger — risk signal detection escalates to security-auditor automatically
- Rate limiting — MCP tool loop detection prevents runaway token spend
- Session continuity — work tracked and handoff note written at session end

### UNDERSTAND Phase (Forge-original)
- `onboard` — full codebase orientation: entry points, domain concepts, data flows, reading order
- `understand-arch` — reconstruct architecture from code when no docs exist
- `understand-code` — layered explanation: What → Why → How → Risks → Connections
- `ask-right-questions` — prioritized question generation before features, meetings, or team joins
- `codebase-navigator` agent — systematic codebase mapping grounded only in files actually read

---

## Security Architecture

All security controls are layered:

```
Layer 1: Always-on rules        → rules/security.md (PHI, secrets, auth checklists)
Layer 2: Hook guardrails        → destructive-op-guard, output-secret-filter, security-auto-trigger
Layer 3: Review gates           → code-reviewer, security-auditor (Tier 3)
Layer 4: Agent conventions      → every agent has security defaults built in
Layer 5: Verification           → acceptance criteria must include security criteria
```

No single layer is sufficient. All layers together make security the default, not an afterthought.

---

## Adaptive Pipeline

| Task Size | Path |
|---|---|
| Trivial | Option Zero → fix → commit |
| Small | `/discover` → agent → quick review → commit |
| Medium | `/discover` → `/plan` → `/build` → `/review` |
| Large | `/onboard` (if new) → `/ask` → `/discover` → `/plan` → `/build` → `/review` → `/wrap` |

---

## Author

Built by [Pravin Gayal](https://github.com/pravin-gayal).

---

## License

MIT
