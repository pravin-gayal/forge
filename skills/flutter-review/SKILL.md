---
name: flutter-review
description: Use when reviewing Flutter/Dart changes, or auto-invoked by forge:code-review when pubspec.yaml is present. Runs format/analyze/test, the Flutter audit script, and a checklist for what tools can't see (Riverpod misuse, logic in build, layering, missing states, tests).
---

# Forge — Flutter Review

**Announce at start:** "I'm using the Flutter Review skill."

Plugs into `forge:code-review` as the Flutter domain. Uses its output format
and gate logic; this skill supplies the checks.

## Step 1 — Tools (paste the output; no verdict without it)

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
bash <this skill's dir>/scripts/flutter_audit.sh .
```
- analyze errors/warnings, failing tests, or audit **RED** → CRITICAL/IMPORTANT findings.
- Audit **YELLOW** → confirm by reading the line; report only the real ones.
- The audit is grep-based and line-based: it finds leads (hardcoded values,
  banned imports, layer leaks, imperative navigation, undisposed controllers,
  helper build methods, `MediaQuery.of`, inline futures). It can't see the items below.

## Step 2 — Read the diff for these

**CRITICAL**
- `ref.read(...)` inside `build` (UI won't update) or `ref.watch` inside a callback.
- `state =` after an `await` without `if (!ref.mounted) return;`.
- `context` used after `await` without a `mounted` / `context.mounted` check.
- Secrets/API keys in Dart code or `env/*.json`; tokens in `shared_preferences`.
- Request/response bodies or personal data logged outside `kDebugMode`, or sent to Crashlytics.
- Error text from `error.toString()` / server messages shown to users.

**IMPORTANT**
- Business logic, filtering, formatting or data fetching in a widget's `build` instead of a notifier/repository.
- Notifier or repository holding `BuildContext`, `GoRouter`, `ScaffoldMessenger`; navigation or SnackBars triggered from a notifier instead of `ref.listen`.
- A failed *action* setting the screen's main `AsyncValue` to error (wipes the content) instead of its own action controller.
- Screen missing loading, error-with-retry, or empty state.
- Dio call not wrapped in `guardRequest`; raw `DioException` reaching UI; a new failure mode without an `AppException` + `errorMessage` case + `.arb` string.
- Non-`autoDispose` provider for screen-scoped data; provider for purely local widget state.
- `ref.watch` of a whole object where `select` would avoid rebuilds in a hot path (lists, animations).
- `Column`/`ListView(children:)` over unbounded server data instead of `.builder`.
- Feature importing another feature's `data/` or `presentation/`.
- New notifier/repository/screen without tests per `forge:flutter-testing`; bug fix without a regression test.
- Hand-edited generated file (`*.g.dart`, `*.freezed.dart`, `lib/gen/`, `app_localizations*.dart`).

**SUGGESTION**
- Missing `const`; widget > ~80 lines or > 4 levels deep; per-call `style:` that belongs in `AppTheme`.
- Icon-only button without `tooltip`; image without `semanticLabel`/`excludeFromSemantics`; fixed heights around text.
- Model that should be `freezed`; `switch` on a sealed type that could replace an if-chain.

## Step 3 — Report

Use `forge:code-review`'s findings table. Put tool results first:

```
Format: ✅ | Analyze: ✅ 0 issues | Tests: ✅ 42 passed | Audit: 0 red, 2 yellow (1 confirmed)
```
