#!/usr/bin/env bash
# Forge — SessionStart hook
# Injects the using-forge skill into the session context on startup.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLUGIN_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# Read using-forge skill content
using_forge_content=$(cat "${PLUGIN_ROOT}/skills/using-forge/SKILL.md" 2>&1 || echo "Error reading using-forge skill")

# Escape content for JSON embedding
escape_for_json() {
    local s="$1"
    s="${s//\\/\\\\}"
    s="${s//\"/\\\"}"
    s="${s//$'\n'/\\n}"
    s="${s//$'\r'/\\r}"
    s="${s//$'\t'/\\t}"
    printf '%s' "$s"
}

escaped=$(escape_for_json "$using_forge_content")

session_context="<EXTREMELY_IMPORTANT>\nYou have Forge — an engineering acceleration plugin.\n\n**Below is the full content of your 'forge:using-forge' skill. For all other skills, use the Skill tool:**\n\n${escaped}\n\n</EXTREMELY_IMPORTANT>"

# Output hook result
printf '{\n  "hookSpecificOutput": {\n    "hookEventName": "SessionStart",\n    "additionalContext": "%s"\n  }\n}\n' "$session_context"

exit 0
