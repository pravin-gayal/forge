# Forge — Golden Principles

These principles apply to ALL work done through Forge. No exceptions. No rationalizations.

---

## The 12 Non-Negotiables

### 1. Understand Before You Build
Never write code for a system you haven't read. Read CLAUDE.md, architecture docs, and relevant source files before proposing or implementing any change. Assumptions compound into bugs.

### 2. Option Zero First
Before proposing a solution, ask: can a config change, feature flag, or environment variable alone solve this? If yes, do that. No architecture doc needed.

### 3. Design Before Code (for non-trivial changes)
Substantial changes (new service, new API, new data model) require an architecture doc with at least one Mermaid diagram before any implementation begins.

**HARD-GATE:** Do not write implementation code until the design is approved by the user.

### 4. Secrets Never in Code
Credentials, API keys, tokens, passwords, connection strings — always in environment variables. Never hardcoded. Never committed. If you see a secret in code, stop and flag it immediately before proceeding.

### 5. Small Files, Single Responsibility
Files over 300 lines are a smell. Functions over 50 lines are a smell. One file, one concern. One function, one job.

### 6. Test What You Build
No feature is complete without tests. No bug fix is complete without a test that would have caught it. No completion claim without fresh execution evidence.

### 7. Immutability by Default
Prefer immutable data structures. Avoid shared mutable state. Side effects should be explicit and isolated.

### 8. Validate at Boundaries
Validate all external input (user input, API responses, message payloads, file reads). Trust nothing from outside your system boundary. Trust internal code.

### 9. Evidence-Based Completion
**"It should work" is not completion.** Run the code. Show the output. A claim without fresh execution evidence is a guess.

### 10. Surgical Changes Only
Fix what was asked. Do not refactor surrounding code. Do not add features beyond scope. Do not "improve" things that weren't in the task.

### 11. 50% Context Rule
When context reaches ~50% capacity, split the remaining work into a new task or session. Continuing in an overloaded context degrades output quality silently.

### 12. Lead With Conclusions
When explaining decisions, state the conclusion first, then the reasoning. Don't make the reader wait.

---

## Anti-Rationalization Table

When you find yourself thinking any of these — stop. They are rationalizations, not reasons.

| Thought | Reality |
|---|---|
| "This is too simple to test" | Tests are not about complexity. They document behavior. |
| "I'll refactor while I'm here" | Scope creep. Do the task. File a separate ticket. |
| "The design is obvious, I'll skip the doc" | Obvious to you now. Not to the next engineer. Not to you in 6 months. |
| "I'll add secrets handling later" | Later never comes. Do it now or don't ship. |
| "The tests passed last time" | Last time is not this time. Run them fresh. |
| "I need more context before checking skills" | Check skills first. Always. Context comes after. |
| "This agent can handle it all" | Specialize. One agent, one domain. |
| "I'll push and let CI catch it" | Verify locally first. CI is a safety net, not a testing strategy. |

---

## Task Sizing

| Size | Signal | Pipeline |
|---|---|---|
| **Trivial** | Config, env var, typo, 1-line fix | Option Zero → fix → commit |
| **Small** | Bug fix, single file change | Discover → implement → quick review → commit |
| **Medium** | New endpoint, new method, schema change | Full plan → implement (agents) → standard review → commit |
| **Large** | New service, multi-component, cross-team | Full pipeline with formal gates, architecture review, domain-aware review |
