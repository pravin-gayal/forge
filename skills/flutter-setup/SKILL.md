---
name: flutter-setup
description: Use when creating a new Flutter app or retrofitting an existing one with Forge's production baseline — Riverpod 3, dio, go_router, freezed, gen-l10n, flutter_gen, central theme tokens, Crashlytics, strict lints, env config and CI. Copies verified templates from this skill's templates/ folder.
---

# Forge — Flutter Setup

**Announce at start:** "I'm using the Flutter Setup skill."

Produces a project that analyzes clean under `very_good_analysis` and has one
place for every cross-cutting concern. All files come from `templates/` next
to this SKILL.md (verified against Flutter 3.50 / Dart 3.14, Riverpod 3.5,
dio 5.12, go_router 18, freezed 4). Copy them; don't retype from memory.

## Stack (fixed — do not substitute)

| Concern | Choice |
|---|---|
| State + DI | `flutter_riverpod` 3 (no riverpod codegen) |
| HTTP | `dio`, one instance via `dioProvider` |
| Navigation | `go_router`, paths only in `AppRoutes` |
| Models | `freezed` + `json_serializable` |
| Strings | gen-l10n (`.arb`) → `context.l10n` |
| Assets / fonts | `flutter_gen` → `Assets.images.x`, `FontFamily.x` |
| Theme | Material 3 `ColorScheme.fromSeed` + `AppColors` ThemeExtension + token classes |
| Crashes | Firebase Crashlytics |
| Lints | `very_good_analysis` |
| Tests | `flutter_test`, hand-written fakes, `mocktail` only for third-party classes |

Never add: GetX, `provider`, `flutter_riverpod/legacy.dart`, `http`, `shared_preferences` for tokens.

## Steps

**1. Create (skip for an existing app)**
```bash
flutter create --org <reverse.domain> --platforms android,ios <app_name>
```
Flutter ≥3.47 templates import `package:material_ui/material_ui.dart`. `package:flutter/material.dart` is deprecated — never use it.

**2. Dependencies**
```bash
flutter pub add flutter_riverpod dio go_router freezed_annotation json_annotation flutter_svg firebase_core firebase_crashlytics intl:any
flutter pub add flutter_localizations --sdk=flutter
flutter pub add dev:build_runner dev:freezed dev:json_serializable dev:flutter_gen_runner dev:very_good_analysis dev:mocktail
flutter pub remove flutter_lints
```
Then sort both dependency blocks strictly A→Z, SDK entries included (lint `sort_pub_dependencies`).

**3. pubspec.yaml**
```yaml
flutter:
  generate: true            # gen-l10n
  uses-material-design: true
  assets:
    - assets/images/
    - assets/icons/

flutter_gen:
  output: lib/gen/
  integrations:
    flutter_svg: true
```
Create `assets/images/` and `assets/icons/` (add a `.gitkeep` to each).

**4. Copy templates** — everything under `templates/` into the project root:
`analysis_options.yaml`, `l10n.yaml`, `env/`, `.github/workflows/ci.yaml`, `lib/`, `test/helpers/`.
Append `templates/gitignore.append` to `.gitignore`. Delete the default `test/widget_test.dart`.
Replace the package name in imports:
```bash
grep -rl 'package:app_name/' lib test | xargs sed -i '' 's#package:app_name/#package:<app_name>/#g'   # macOS sed
```
Set `appTitle` in `lib/l10n/app_en.arb` and the seed color in `lib/core/theme/app_palette.dart`.

**5. Firebase + Crashlytics**
```bash
dart pub global activate flutterfire_cli
flutterfire configure        # writes lib/firebase_options.dart and native config
```
Commit `firebase_options.dart` (it holds no secrets). For release builds:
```bash
flutter build appbundle --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
firebase crashlytics:symbols:upload --app=<android-app-id> build/symbols
```
If staging and prod need separate Firebase projects, use native flavors
(https://docs.flutter.dev/deployment/flavors) with `flutterfire configure` per flavor.

**6. Generate + verify (must all pass before reporting done)**
```bash
flutter gen-l10n
dart run build_runner build
dart format --output=none --set-exit-if-changed lib test
flutter analyze            # expect: No issues found!
flutter test
flutter run --dart-define-from-file=env/dev.json
```
`Env.validate()` throws at startup if the env file was not passed — intended.

## What each template gives you

| File | Purpose |
|---|---|
| `lib/main.dart` | Firebase init, Crashlytics hooks (release only), `ProviderScope` with retry policy + crash observer |
| `lib/app/app.dart`, `router.dart` | `MaterialApp.router`, themes, l10n; `routerProvider` + `AppRoutes` |
| `lib/core/env/env.dart` | Typed `--dart-define` config |
| `lib/core/errors/` | Sealed `AppException`, Dio→AppException mapping, `errorMessage()` → localized text, retry policy, Crashlytics `ProviderObserver` |
| `lib/core/network/` | `dioProvider`, `guardRequest()` |
| `lib/core/theme/` | `AppPalette` (only file with color literals), `AppColors` extension, `AppSpacing/AppRadius/AppSizes/AppDurations/AppBreakpoints`, `AppTheme` |
| `lib/core/extensions/context_x.dart` | `context.colors`, `context.text`, `context.appColors`, `context.l10n` |
| `lib/core/widgets/` | `LoadingView`, `ErrorView` |
| `test/helpers/pump_app.dart` | `tester.pumpApp(widget, overrides: [...])` |
| `.github/workflows/ci.yaml` | format → gen → analyze → test |

## Gotchas found while verifying these templates

- `dart fix --apply` deletes `baseUrl: Env.apiBaseUrl` as a "redundant argument" (the analyzer sees the define's `''` default). The template carries an `// ignore:` — keep it, and review every `dart fix` diff that touches `Env.*`.
- Dart 3.14 + very_good_analysis prefer `const new({super.key});` constructors. `dart fix --apply` converts; both forms compile.
- `DioExceptionType` has `transformTimeout`; a switch without it doesn't compile.
- Generated files are git-ignored; after a fresh clone run `flutter gen-l10n && dart run build_runner build`.

Next: build features with `forge:flutter-feature`.
