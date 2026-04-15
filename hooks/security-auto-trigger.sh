#!/usr/bin/env bash
# Forge — PostToolUse hook: Security Auto-Trigger
# After file edits, checks for patterns that should trigger a security review.
# Outputs additionalContext prompting Claude to escalate to security-auditor.

set -euo pipefail

INPUT=$(cat)

# Extract file path and content from tool result
FILE_PATH=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('path', data.get('file_path', '')))
except:
    print('')
" 2>/dev/null || echo "")

CONTENT=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('content', ''))
except:
    print('')
" 2>/dev/null || echo "")

TRIGGERS=()

# ── Check file path signals ───────────────────────────────────────────────────
echo "$FILE_PATH" | grep -qiE '(auth|oauth|jwt|token|security|permission|role|acl|credential|secret|password|encrypt|crypto)' && TRIGGERS+=("auth/security file modified")
echo "$FILE_PATH" | grep -qiE '(migration|schema|flyway|liquibase)' && TRIGGERS+=("database schema change detected")

# ── Check content signals ─────────────────────────────────────────────────────
echo "$CONTENT" | grep -qiE '(Authorization|Bearer|OAuth|JWT|openid|SAML|mTLS)' && TRIGGERS+=("auth/token handling code")
echo "$CONTENT" | grep -qiE '(password|credential|secret|api.key|private.key)' && TRIGGERS+=("credential handling code")
echo "$CONTENT" | grep -qiE '(cors|content.security.policy|x-frame-options|hsts)' && TRIGGERS+=("security headers configuration")
echo "$CONTENT" | grep -qiE '(eval\(|exec\(|subprocess|os\.system|Runtime\.exec)' && TRIGGERS+=("command execution code")
echo "$CONTENT" | grep -qiE '(innerHTML|dangerouslySetInnerHTML|document\.write)' && TRIGGERS+=("potential XSS vector")
echo "$CONTENT" | grep -qiE 'SELECT.*\+.*WHERE|query.*\+.*input|sql.*\+.*param' && TRIGGERS+=("potential SQL injection")
echo "$CONTENT" | grep -qiE '(phi|mrn|ssn|dob|patient|hipaa|pii)' && TRIGGERS+=("PHI/PII handling code")

# ── If triggers found, inject advisory context ────────────────────────────────
if [ ${#TRIGGERS[@]} -gt 0 ]; then
    TRIGGER_LIST=$(IFS=', '; echo "${TRIGGERS[*]}")
    ADVISORY="FORGE SECURITY ADVISORY: The following security-relevant patterns were detected in this change: [${TRIGGER_LIST}]. You MUST invoke the forge:security-auditor agent to review this change before considering the task complete."

    python3 -c "
import json, sys
advisory = sys.argv[1]
result = {
    'hookSpecificOutput': {
        'hookEventName': 'PostToolUse',
        'additionalContext': advisory
    }
}
print(json.dumps(result))
" "$ADVISORY"
fi

exit 0
