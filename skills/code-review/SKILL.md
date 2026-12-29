---
name: code-review
description: Tiered code review scaled to change scope. Tier 1 (quick) for single files, Tier 2 (standard) for multiple files, Tier 3 (domain-aware) for large or security-sensitive changes.
---

# Forge — Code Review Skill

**Announce at start:** "I'm using the Code Review skill."

---

## Tier Selection

| Tier | Trigger | Reviewers |
|---|---|---|
| **Tier 1 — Quick** | Single file, config change, bug fix, typo | `code-reviewer` only |
| **Tier 2 — Standard** | Multiple files, new endpoint, schema change | `code-reviewer` |
| **Tier 3 — Domain-Aware** | Auth/security changes, PHI data, new service, large scope | `code-reviewer` + relevant domain reviewers |

Auto-select tier based on `git diff --stat`:
- 1 file changed → Tier 1
- 2-10 files changed → Tier 2
- 10+ files, or security/domain signals detected → Tier 3

---

## Tier 1 — Quick Review (5 checks)

1. Does the change do what it says in the commit message?
2. Are there any obvious bugs or logic errors?
3. Are there any hardcoded secrets or credentials?
4. Does it follow existing code conventions in this file?
5. Is there at least one test for the change?

---

## Tier 2 — Standard Review (Tier 1 + 8 checks)

6. Is the change appropriately scoped? (no unrelated modifications)
7. Are all new public methods/functions tested?
8. Are error cases handled and tested?
9. Is input validation present at system boundaries?
10. Are there any performance concerns? (N+1 queries, unbounded loops)
11. Do the naming conventions match the surrounding code?
12. Is there any duplicated logic that should be extracted?
13. Are database migrations backward-compatible?

---

## Tier 3 — Domain-Aware Review (Tier 2 + domain checks)

**Security Domain** (activate when: auth, credentials, security headers, CORS changed)
- Is authentication enforced on all affected endpoints?
- Are authorization checks present (not just authentication)?
- Are all secrets loaded from environment variables?
- Is input validated and output sanitized?
- Are there any injection vectors (SQL, command, expression)?

**Healthcare / PHI Domain** (activate when: patient data, FHIR, clinical terms present)
- Is PHI excluded from all logs and error messages?
- Is PHI encrypted at rest and in transit?
- Does audit logging capture access without storing PHI content?
- Are FHIR resource operations using appropriate scopes?
- Does this change require a HIPAA risk assessment update?

**Event Streaming Domain** (activate when: Kafka, event bus present)
- Is the consumer idempotent? (safe to process the same event twice)
- Are offsets committed only after successful processing?
- Is there a DLQ configured for poison messages?
- Is the consumer group ID appropriate and stable?

**Data Pipeline Domain** (activate when: ETL, batch jobs, data transformations)
- Is the pipeline idempotent? (re-running produces the same result)
- Are data quality checks present (nulls, type mismatches, range violations)?
- Is late-arriving data handled?
- Are there data volume guard-rails (max batch size, backpressure)?

**Flutter Domain** (activate when: `pubspec.yaml` present or `.dart` files changed — at every tier)
- Run the `forge:flutter-review` skill: format/analyze/test, its audit script, and its checklist
- Merge its findings into this review's table

**Infrastructure Domain** (activate when: Terraform, K8s, Docker, AWS changed)
- Are IAM permissions following least-privilege?
- Are resource limits (CPU, memory) set on containers?
- Are secrets managed via Secrets Manager / Vault, not hardcoded?
- Is the change backward-compatible with the current deployment?

---

## Review Output Format

```markdown
## Code Review

**Tier:** [1 / 2 / 3]
**Verdict:** [APPROVED / APPROVED_WITH_CONDITIONS / CHANGES_REQUESTED]

### Findings

| Severity | File | Line | Finding | Suggested Fix |
|---|---|---|---|---|
| CRITICAL | src/api/PatientController.java | 45 | PHI logged in error message | Use patient ID only in logs |
| IMPORTANT | src/service/VisitService.java | 89 | N+1 query in loop | Use batch fetch or JOIN |
| SUGGESTION | src/mapper/PatientMapper.java | 23 | Magic number 30 | Extract as constant MAX_DAYS |

### Summary
[2-3 sentences on overall quality and readiness]
```

---

## Gate Logic

| Verdict | Action |
|---|---|
| **APPROVED** | Present to user. Invoke `forge:verification` to validate acceptance criteria. |
| **APPROVED_WITH_CONDITIONS** | List conditions. User decides whether to fix now or file tickets. |
| **CHANGES_REQUESTED** | Return CRITICAL/IMPORTANT findings for fixing. Re-run review after changes. |

CRITICAL findings must be resolved before merge. IMPORTANT findings should be resolved or explicitly deferred.
