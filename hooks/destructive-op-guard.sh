#!/usr/bin/env bash
# Forge — PreToolUse hook: Destructive Operation Guard
# Intercepts Bash tool calls and blocks dangerous commands.
# Exit 0 = allow. Exit 2 = block.

set -euo pipefail

INPUT=$(cat)

# Extract command from JSON input using Python (available everywhere)
COMMAND=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    cmd = data.get('command', data.get('input', {}).get('command', ''))
    print(cmd)
except:
    print('')
" 2>/dev/null || echo "")

if [ -z "$COMMAND" ]; then
    exit 0
fi

UPPER_CMD=$(echo "$COMMAND" | tr '[:lower:]' '[:upper:]')

block() {
    local reason="$1"
    echo "FORGE GUARD BLOCKED: ${reason}" >&2
    echo "Command: $(echo "$COMMAND" | head -c 200)" >&2
    exit 2
}

# ── Git Destructive Operations ───────────────────────────────────────────────
echo "$COMMAND" | grep -qE 'git\s+push\s+(-f|--force)' && block "Force push detected — this can overwrite remote history. Push manually after review."
echo "$COMMAND" | grep -qE 'git\s+reset\s+--hard' && block "git reset --hard detected — this discards uncommitted changes permanently."
echo "$COMMAND" | grep -qE 'git\s+clean\s+.*-f' && block "git clean -f detected — this permanently deletes untracked files."
echo "$COMMAND" | grep -qE 'git\s+branch\s+-D' && block "git branch -D detected — force branch delete. Do this manually."

# ── File System Destructive Operations ───────────────────────────────────────
echo "$COMMAND" | grep -qE 'rm\s+-rf\s+/' && block "rm -rf / detected — this would delete the entire filesystem."
echo "$COMMAND" | grep -qE 'rm\s+-rf\s+~' && block "rm -rf ~ detected — this would delete the home directory."
echo "$COMMAND" | grep -qE 'rm\s+-rf\s+\*' && block "rm -rf * detected — this deletes all files in current directory."
echo "$COMMAND" | grep -qP 'rm\s+-rf\s+(?!.*tmp|.*cache|.*build|.*dist|.*node_modules|.*\.pyc|.*__pycache__)' 2>/dev/null && {
    # Warn but allow (non-blanket rm -rf on specific paths)
    echo "FORGE GUARD WARNING: rm -rf on specific path. Verify this is intentional." >&2
}

# ── Database Destructive Operations ──────────────────────────────────────────
echo "$UPPER_CMD" | grep -qP 'DROP\s+(TABLE|DATABASE|SCHEMA|INDEX)' && block "SQL DROP statement detected — destructive DDL requires manual execution."
echo "$UPPER_CMD" | grep -qP 'TRUNCATE\s+TABLE' && block "SQL TRUNCATE detected — this permanently removes all rows."
echo "$UPPER_CMD" | grep -qP 'DELETE\s+FROM\s+\w+\s*;' && block "DELETE without WHERE clause detected — this deletes all rows."
echo "$UPPER_CMD" | grep -qP 'ALTER\s+TABLE\s+\w+\s+DROP\s+COLUMN' && block "ALTER TABLE DROP COLUMN detected — this permanently removes column data."

# ── Credential Exposure ───────────────────────────────────────────────────────
echo "$COMMAND" | grep -qE 'curl.*(-H|--header).*[Aa]uthorization.*Bearer\s+[a-zA-Z0-9\-._~+/]{20,}' && block "Potential credential in curl command — use environment variables instead."

# ── Production Environment Safeguards ────────────────────────────────────────
echo "$COMMAND" | grep -qiE '(kubectl|helm)\s+(delete|uninstall|rollback)' && block "Kubernetes destructive operation detected — requires manual execution in production."

exit 0
