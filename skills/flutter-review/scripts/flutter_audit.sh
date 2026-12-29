#!/usr/bin/env bash
# Forge — Flutter audit: grep-based checks for what `flutter analyze` can't see.
# Heuristic, line-based. Every hit is a lead to confirm, not proof.
# Usage: flutter_audit.sh [project_root]   Exit 1 if any RED finding.
set -uo pipefail

ROOT="${1:-.}"
LIB="$ROOT/lib"
[ -d "$LIB" ] || { echo "No lib/ under $ROOT"; exit 2; }

RED=0; YELLOW=0

# Files we audit: hand-written Dart under lib/, minus generated and theme.
files_excluding() {   # $1 = path regex to exclude; '+regex' = include only; '' = all
  find "$LIB" -name '*.dart' \
    ! -name '*.g.dart' ! -name '*.freezed.dart' ! -name 'firebase_options.dart' \
    ! -path "$LIB/gen/*" ! -path "$LIB/l10n/*" |
    { case "$1" in
        '') cat ;;
        +*) grep -E "${1#+}" ;;
        *) grep -vE "$1" ;;
      esac; }
}

report() {   # $1 sev, $2 id, $3 message, $4 hits
  [ -z "$4" ] && return
  local n; n=$(printf '%s\n' "$4" | wc -l | tr -d ' ')
  if [ "$1" = RED ]; then RED=$((RED + n)); else YELLOW=$((YELLOW + n)); fi
  printf '\n[%s] %s — %s (%s)\n' "$1" "$2" "$3" "$n"
  printf '%s\n' "$4" | sed "s#^$ROOT/##" | head -25 | sed 's/^/  /'
  [ "$n" -gt 25 ] && echo "  … $((n - 25)) more"
}

check() {    # $1 sev, $2 id, $3 msg, $4 regex, $5 path filter (see above), $6 exclude-line-regex
  local hits
  hits=$(files_excluding "${5:-}" | xargs grep -nE "$4" 2>/dev/null |
    grep -vE '^[^:]+:[0-9]+:[[:space:]]*//' |
    { if [ -n "${6:-}" ]; then grep -vE "$6"; else cat; fi; } || true)
  report "$1" "$2" "$3" "$hits"
}

THEME='/lib/core/theme/'

# ── Design system ──────────────────────────────────────────────────────────
check RED    HARDCODED_COLOR   'Color literal outside core/theme — use context.colors / context.appColors' \
  'Color\(0x|Color\.fromARGB|Color\.fromRGBO|Colors\.[a-z]+' "$THEME" 'Colors\.transparent'
check RED    HARDCODED_STRING  'User-facing string literal — move to .arb, use context.l10n' \
  "(Text|SelectableText)\(\s*['\"][^'\"]*[A-Za-z]|(labelText|hintText|helperText|errorText|tooltip|semanticLabel|semanticsLabel|title|message|label):\s*['\"][^'\"]*[A-Za-z]" "$THEME|/lib/app/router.dart"
check RED    HARDCODED_ASSET   'Asset path string — use flutter_gen Assets.*' "['\"]assets/"
check YELLOW HARDCODED_FONTSIZE 'fontSize literal — use context.text roles' 'fontSize:\s*[0-9]' "$THEME"
check YELLOW HARDCODED_SPACING 'Numeric padding/gap — use AppSpacing' \
  'EdgeInsets\.[a-zA-Z]+\([^)]*[^A-Za-z_.][1-9][0-9]*(\.[0-9]+)?|SizedBox\((width|height):\s*[1-9]' "$THEME"
check YELLOW HARDCODED_RADIUS  'Numeric radius — use AppRadius' '(BorderRadius\.circular|Radius\.circular)\(\s*[1-9]' "$THEME"
check YELLOW HARDCODED_DURATION 'Inline Duration in a widget — use AppDurations' 'Duration\((milliseconds|seconds):' "$THEME|/lib/core/network/|/lib/core/errors/"

# ── Architecture / state ───────────────────────────────────────────────────
check RED    BANNED_PACKAGE    'GetX / provider / Riverpod legacy import' \
  "package:get/|package:provider/|flutter_riverpod/legacy\.dart|package:http/http\.dart"
check RED    DEPRECATED_MATERIAL 'package:flutter/material.dart is deprecated — use package:material_ui/material_ui.dart' \
  "package:flutter/material\.dart"
check RED    LAYER_DIO_IN_UI   'dio imported in presentation/domain — only repositories talk to dio' \
  "package:dio/" '+/(presentation|domain)/'
check RED    LAYER_UI_IN_DOMAIN 'Flutter UI imported in domain/' "package:(material_ui|flutter/(material|widgets|cupertino))" '+/domain/'
check RED    NAV_IMPERATIVE    'Navigator.push / MaterialPageRoute — use go_router + AppRoutes' \
  'Navigator\.(push|pushNamed|pushReplacement)|Navigator\.of\([^)]*\)\.push|MaterialPageRoute\('
check RED    CONTEXT_IN_NOTIFIER 'BuildContext/navigation inside a notifier or repository' \
  'BuildContext|GoRouter|ScaffoldMessenger' '+/data/|_(controller|notifier|repository)\.dart$'
check YELLOW HELPER_BUILD_METHOD 'Widget-returning helper method — extract a widget class' 'Widget\s+_build[A-Z][A-Za-z0-9]*\('
check YELLOW MEDIAQUERY_OF     'MediaQuery.of(context).x — use MediaQuery.sizeOf/paddingOf' 'MediaQuery\.of\([^)]*\)\.(size|padding|viewInsets|viewPadding|textScaler)'
check YELLOW INLINE_FUTURE     'FutureBuilder/StreamBuilder future created inline — get it from a provider' \
  '(future|stream):\s*[A-Za-z_][A-Za-z0-9_.]*\('
check YELLOW SHRINKWRAP        'shrinkWrap: true — usually a nested-scroll smell; use slivers' 'shrinkWrap:\s*true'
check YELLOW OPACITY_ZERO      'Opacity(opacity: 0) — use Visibility or a conditional' '(^|[^A-Za-z])Opacity\(\s*opacity:\s*0(\.0)?\s*[,)]'
check YELLOW RAW_TOSTRING_ERR  'error.toString() shown to users — use errorMessage()' 'Text\([^)]*(error|e|err)\.toString\(\)'

# ── Undisposed controllers (per file: created > disposed) ──────────────────
undisposed=""
for f in $(files_excluding ''); do
  created=$(grep -cE '(TextEditingController|AnimationController|ScrollController|PageController|TabController|FocusNode)\(' "$f" || true)
  [ "$created" -eq 0 ] && continue
  disposed=$(grep -cE '\.dispose\(\)|\.cancel\(\)' "$f" || true)
  [ "$created" -gt "$disposed" ] && undisposed+="$f: creates $created controller(s), disposes $disposed"$'\n'
done
report RED UNDISPOSED_CONTROLLER 'Controller created but not disposed' "${undisposed%$'\n'}"

echo
echo "Flutter audit: $RED red, $YELLOW yellow"
[ "$RED" -eq 0 ]
