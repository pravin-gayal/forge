# Forge — Security Rules

These rules apply to ALL work. Security is not a phase — it is a continuous constraint.

---

## Mandatory Pre-Commit Checks

Before any commit, verify ALL of the following:

- [ ] No hardcoded credentials (API keys, passwords, tokens, connection strings)
- [ ] No PHI/PII in logs, error messages, or responses
- [ ] All external input is validated and sanitized
- [ ] No SQL injection vectors (parameterized queries only)
- [ ] No XSS vectors (output encoding where applicable)
- [ ] Authentication is required on all non-public endpoints
- [ ] Authorization checks are present (not just authentication)
- [ ] Error messages do not expose stack traces, internal paths, or system details
- [ ] Rate limiting is configured on public-facing APIs
- [ ] Secrets are loaded from environment variables with existence validation

---

## Secret Management — The Only Acceptable Pattern

```
# NEVER
api_key = "sk-abc123..."
password = "my-prod-password"

# ALWAYS
api_key = os.environ["OPENAI_API_KEY"]
if not api_key:
    raise EnvironmentError("OPENAI_API_KEY is required")
```

If you encounter a hardcoded secret anywhere in the codebase: **stop all work, flag it to the user immediately, do not commit.**

---

## PHI/PII Handling (Healthcare Projects)

When working in healthcare or any system handling personal data:

- Never log patient identifiers (MRN, SSN, DOB, name, address, phone)
- Never include PHI in error messages or exception details
- Ensure PHI is encrypted at rest and in transit
- FHIR resources containing PHI must use HTTPS only
- Audit logs must record access without storing the PHI content accessed
- De-identify data before using in non-production environments

---

## Authentication & Authorization

- Use established libraries — never roll your own auth
- OAuth 2.0 / OIDC for external-facing APIs
- mTLS for service-to-service in production
- JWT tokens: validate signature, expiry, issuer, and audience
- Never trust client-supplied role or permission claims without server-side validation
- Principle of least privilege: request only the scopes/permissions actually needed

---

## Input Validation

- Validate at the system boundary (API handlers, message consumers, file parsers)
- Reject unknown fields — don't silently ignore them
- Enforce data type, length, and format constraints
- Validate content-type headers before parsing request bodies

---

## Incident Response Protocol

When a security vulnerability is found:

1. **Stop** — do not continue building on top of vulnerable code
2. **Escalate** — invoke `forge:security-auditor` agent immediately
3. **Assess** — determine scope: is it in production? Is data exposed?
4. **Fix critical issues first** — before any other work resumes
5. **Rotate** any compromised secrets immediately
6. **Document** — what was found, when, what was done

---

## Remote Session Safety

If using Claude Code remote sessions:
- Never share session URLs in public channels (Slack public channels, GitHub issues)
- Close inactive sessions promptly
- Use VPN on untrusted networks
- Monitor `~/.claude/security.log` for anomaly alerts from hooks

---

## Security Review Triggers

Automatically escalate to `forge:security-auditor` when any of these are present:
- Authentication or authorization logic changes
- New external API integrations
- Changes to secrets loading or configuration
- Database schema changes touching user/patient data
- New file upload or download functionality
- Changes to CORS, CSP, or security headers
- Dependency upgrades for security-sensitive libraries (auth, crypto, http)
