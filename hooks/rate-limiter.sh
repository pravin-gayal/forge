#!/usr/bin/env bash
# Forge — PreToolUse hook: MCP Rate Limiter
# Prevents runaway MCP tool call loops that burn tokens and API quota.
# Tracks call counts per tool per session. Warns at threshold, blocks at hard limit.

set -euo pipefail

INPUT=$(cat)
TOOL_NAME="${CLAUDE_TOOL_NAME:-unknown}"
SESSION_ID="${CLAUDE_SESSION_ID:-default}"
COUNTER_DIR="${HOME}/.claude/forge-rate-limits/${SESSION_ID}"
WARN_THRESHOLD=20
HARD_LIMIT=50

mkdir -p "$COUNTER_DIR"

COUNTER_FILE="${COUNTER_DIR}/${TOOL_NAME}.count"

# Read current count
COUNT=0
[ -f "$COUNTER_FILE" ] && COUNT=$(cat "$COUNTER_FILE")
COUNT=$((COUNT + 1))
echo "$COUNT" > "$COUNTER_FILE"

if [ "$COUNT" -ge "$HARD_LIMIT" ]; then
    echo "FORGE RATE LIMIT: Tool '${TOOL_NAME}' called ${COUNT} times this session (hard limit: ${HARD_LIMIT}). This may indicate a loop. Stopping to prevent runaway costs. Reset by starting a new session." >&2
    exit 2
fi

if [ "$COUNT" -ge "$WARN_THRESHOLD" ]; then
    python3 -c "
import json, sys
msg = f'FORGE WARNING: Tool \"{sys.argv[1]}\" has been called {sys.argv[2]} times this session. If this is a loop, stop and reassess. Hard limit is {sys.argv[3]}.'
print(json.dumps({'hookSpecificOutput': {'hookEventName': 'PreToolUse', 'additionalContext': msg}}))
" "$TOOL_NAME" "$COUNT" "$HARD_LIMIT"
fi

exit 0
