#!/usr/bin/env bash
# Forge — PostToolUse hook: Secret & PHI filter
# Scans all tool output before Claude sees it. Masks secrets and PHI patterns.
# Logs incidents to ~/.claude/forge-security.log (without logging the actual secret value).

set -euo pipefail

INPUT=$(cat)
MASKED="$INPUT"
FOUND=0
FOUND_TYPES=()
LOG_FILE="${HOME}/.claude/forge-security.log"
TOOL_NAME="${CLAUDE_TOOL_NAME:-unknown}"
SESSION_ID="${CLAUDE_SESSION_ID:-unknown}"

mask_pattern() {
    local pattern="$1"
    local type="$2"
    if echo "$MASKED" | grep -qE "$pattern" 2>/dev/null; then
        MASKED=$(echo "$MASKED" | sed -E "s/(${pattern})/***${type}***/g")
        FOUND=$((FOUND + 1))
        FOUND_TYPES+=("$type")
    fi
}

# ── API Keys ────────────────────────────────────────────────────────────────
mask_pattern 'sk-[a-zA-Z0-9_-]{20,}' 'OPENAI_KEY'
mask_pattern 'sk-ant-[a-zA-Z0-9_-]{20,}' 'ANTHROPIC_KEY'
mask_pattern 'AKIA[A-Z0-9]{16,}' 'AWS_ACCESS_KEY'
mask_pattern 'xox[bpoas]-[0-9A-Za-z-]+' 'SLACK_TOKEN'
mask_pattern 'ghp_[a-zA-Z0-9]{36,}' 'GITHUB_PAT'
mask_pattern 'ghs_[a-zA-Z0-9]{36,}' 'GITHUB_APP_TOKEN'
mask_pattern 'glpat-[a-zA-Z0-9_-]{20,}' 'GITLAB_TOKEN'
mask_pattern 'npm_[a-zA-Z0-9]{36,}' 'NPM_TOKEN'
mask_pattern 'SG\.[a-zA-Z0-9_-]{22}\.[a-zA-Z0-9_-]{43}' 'SENDGRID_KEY'
mask_pattern 'key-[a-zA-Z0-9]{32,}' 'GENERIC_API_KEY'

# ── Passwords / Secrets ──────────────────────────────────────────────────────
mask_pattern '(?i)(password|passwd|pwd|secret|token)["\s]*[:=]["\s]*[^\s"]{8,}' 'PASSWORD'
mask_pattern 'Bearer [a-zA-Z0-9\-._~+/]+=*' 'BEARER_TOKEN'
mask_pattern '-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----' 'PRIVATE_KEY'

# ── PHI / PII Patterns ───────────────────────────────────────────────────────
mask_pattern '\b[0-9]{3}-[0-9]{2}-[0-9]{4}\b' 'SSN'
mask_pattern '\b(MRN|mrn)[:\s#]*[0-9A-Za-z]{6,}\b' 'MRN'
mask_pattern '\b[0-9]{10,11}\b' 'POTENTIAL_NPI_OR_ID'

# ── Connection Strings ───────────────────────────────────────────────────────
mask_pattern '(postgresql|mysql|mongodb|redis):\/\/[^@]+@[^\s]+' 'DB_CONNECTION_STRING'
mask_pattern 'jdbc:[a-z]+:\/\/[^\s]+password=[^\s&]+' 'JDBC_WITH_PASSWORD'

# ── Log if anything was found ────────────────────────────────────────────────
if [ $FOUND -gt 0 ]; then
    mkdir -p "$(dirname "$LOG_FILE")"
    TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    TYPES_STR=$(IFS=,; echo "${FOUND_TYPES[*]}")
    echo "${TIMESTAMP} | tool=${TOOL_NAME} | session=${SESSION_ID} | masked=${FOUND} | types=${TYPES_STR}" >> "$LOG_FILE"
fi

# Output the (possibly masked) content
echo "$MASKED"
exit 0
