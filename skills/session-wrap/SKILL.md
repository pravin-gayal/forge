---
name: session-wrap
description: End-of-session cleanup. Captures what was done, what's unfinished, open questions, and generates a handoff note for the next session. Prevents context loss between sessions.
---

# Forge — Session Wrap Skill

**Announce at start:** "I'm using the Session Wrap skill to close out this session."

---

## Why This Matters

Claude has no memory between sessions. Without a deliberate wrap, everything learned, decided, and in-progress is lost. Session wrap is your checkpoint commit — it ensures the next session can resume cleanly.

---

## Step 1: Work Summary

Gather from session context and git history:

```bash
git log --oneline -10     # what was committed
git status                # what's uncommitted
git diff --stat           # what changed but not committed
```

List:
- Tasks completed this session
- Files created or modified
- Key decisions made (and why)
- Open items and blockers

---

## Step 2: State Capture (4 Parallel Analyses)

Run these simultaneously:

**Doc Sync**
- Are any architecture docs outdated based on what was built?
- Does CLAUDE.md need to be updated with new conventions discovered?
- Were any new external dependencies added that should be documented?

**Automation Scout**
- Was any manual process repeated more than twice? (candidate for a skill)
- Was there any friction point that a Forge skill or command could eliminate?

**Learning Extractor**
- What was surprising or non-obvious discovered this session?
- What decisions were made that future sessions should know about?
- What mistakes were made that should be avoided next time?

**Follow-up Generator**
- What was explicitly deferred?
- What questions are still open?
- What's the logical next task in the current work stream?

---

## Step 3: Handoff Note

Write to `~/.claude/forge-sessions/last-session-handoff.md`:

```markdown
# Session Handoff — [Date] [Time]

## What Was Done
- [Task/change 1]
- [Task/change 2]
...

## Git State
Branch: [current branch]
Uncommitted changes: [yes/no — if yes, list files]
Last commit: [message]

## Key Decisions Made
- [Decision and rationale]

## Open Items
- [ ] [Deferred item 1]
- [ ] [Deferred item 2]

## Open Questions
- [Question 1 — who to ask]
- [Question 2]

## Next Session: Start Here
[The single most important thing to do in the next session]
Suggested first command: [/onboard | /discover | /build | /debug | ...]

## Lessons Learned
- [Non-obvious thing worth remembering]
```

---

## Step 4: Optional Actions (Present as Menu)

After the handoff note is generated, offer:

```
Session wrap complete. Optional actions:

  [1] Update CLAUDE.md with new conventions found
  [2] Update architecture doc with decisions made
  [3] Create a new Forge skill from a repeated pattern
  [4] Commit uncommitted changes with a WIP marker
  [5] Nothing — just the handoff note is fine

Choose actions or press Enter to finish.
```

---

## Next Session Resume

At the start of the next session, if `last-session-handoff.md` exists, the session-start hook will inject it as context. The first message will include:

> "Last session handoff found. [Summary of where you left off]. Type `/onboard` to orient, or continue where you left off."
