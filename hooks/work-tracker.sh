#!/usr/bin/env bash
# Forge — TaskCompleted + Stop hook: Work Tracker
# Records completed work to a session log for cross-session continuity.
# On Stop, summarizes the session and writes a handoff note.

set -euo pipefail

EVENT="${FORGE_HOOK_EVENT:-TaskCompleted}"
LOG_DIR="${HOME}/.claude/forge-sessions"
SESSION_ID="${CLAUDE_SESSION_ID:-$(date +%Y%m%d-%H%M%S)}"
LOG_FILE="${LOG_DIR}/${SESSION_ID}.log"
HANDOFF_FILE="${LOG_DIR}/last-session-handoff.md"

mkdir -p "$LOG_DIR"

if [ "$EVENT" = "TaskCompleted" ]; then
    INPUT=$(cat)
    TASK_DESC=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('description', data.get('task', 'Unknown task')))
except:
    print('Task completed')
" 2>/dev/null || echo "Task completed")

    TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    echo "${TIMESTAMP} | COMPLETED | ${TASK_DESC}" >> "$LOG_FILE"
fi

if [ "$EVENT" = "Stop" ]; then
    TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    BRANCH=$(git branch --show-current 2>/dev/null || echo "not-a-git-repo")
    UNCOMMITTED=$(git status --short 2>/dev/null | wc -l | tr -d ' ')

    cat > "$HANDOFF_FILE" <<EOF
# Forge Session Handoff
Generated: ${TIMESTAMP}
Session: ${SESSION_ID}

## Git State
Branch: ${BRANCH}
Uncommitted changes: ${UNCOMMITTED} files

## Completed Work This Session
$(cat "$LOG_FILE" 2>/dev/null || echo "No tasks logged")

## Resume Instructions
- Review uncommitted changes: \`git status\`
- Continue on branch: \`${BRANCH}\`
- Run tests before any new commits
EOF

    echo "FORGE: Session handoff written to ${HANDOFF_FILE}" >&2
fi

exit 0
