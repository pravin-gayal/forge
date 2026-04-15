# Forge — Git Workflow Rules

These rules apply to ALL agents and ALL work done through Forge.

---

## Branch Strategy

1. Never work directly on `main`, `master`, or `develop`
2. Always pull latest before creating a branch: `git pull origin <base-branch>`
3. Branch naming: `feature/<ticket>-<short-description>` or `fix/<ticket>-<short-description>`
4. One logical unit of work per branch

```bash
# Before any work begins
git checkout develop
git pull origin develop
git checkout -b feature/PROJ-123-add-patient-api
```

---

## Commit Rules

- One logical commit per task (not one per file, not one per hour)
- Commit message explains **why**, not what (the diff shows what)
- Present tense, imperative mood: "Add patient API endpoint" not "Added" or "Adding"
- No `Co-Authored-By` lines
- No AI attribution in commit messages
- No WIP commits on shared branches

**Good commit message:**
```
Add patient visit API to support site-of-care optimization

Visit data was previously fetched inline during care gap analysis,
causing N+1 queries and 4s response times. Dedicated endpoint
allows async prefetch and reduces p99 latency to <200ms.
```

**Bad commit message:**
```
fix stuff
updated files
WIP
changes
```

---

## The Hard Stop — Never Push

Forge agents **commit** but **never push**.

After all work is committed:
```
Changes committed to feature/<branch-name> (N commits).
Ready for your review. Please push when satisfied:
  git push -u origin feature/<branch-name>
```

The user reviews and pushes. This is the human-in-the-loop gate before anything reaches the remote.

---

## Pre-Commit Checklist

Before any commit:
- [ ] Security rules satisfied (no secrets, no PHI in logs)
- [ ] Tests pass locally
- [ ] No unintended file modifications (check `git diff --stat`)
- [ ] No debug code left in (`console.log`, `print`, `TODO: remove`)
- [ ] Commit message is meaningful

---

## Merge Conflicts

Never auto-resolve merge conflicts. Stop, present the conflict to the user, and ask how to resolve. A wrong auto-resolution corrupts history silently.

---

## What Agents Must Do Before Starting Any Code Work

1. `git branch --show-current` — confirm which branch
2. If on `main`/`master`/`develop`: pull and create feature branch
3. If already on a feature branch: verify it's up to date
4. Confirm branch to user before writing any code
