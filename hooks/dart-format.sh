#!/usr/bin/env bash
# Forge — PostToolUse hook: format Dart files right after Claude edits them.
# Silent no-op for non-Dart files, generated files, or when dart isn't installed.

INPUT=$(cat)
FILE_PATH=$(printf '%s' "$INPUT" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    ti = d.get('tool_input', {}) or {}
    print(ti.get('file_path') or d.get('file_path', ''))
except Exception:
    print('')
" 2>/dev/null)

case "$FILE_PATH" in
  *.g.dart|*.freezed.dart|*/lib/gen/*|*/app_localizations*.dart) exit 0 ;;
  *.dart) ;;
  *) exit 0 ;;
esac

[ -f "$FILE_PATH" ] && command -v dart >/dev/null 2>&1 && dart format "$FILE_PATH" >/dev/null 2>&1
exit 0
