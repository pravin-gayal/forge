---
name: flutter-design-system
description: Use for any Flutter UI work — screens, widgets, styling, adding a color, spacing, text style, icon, image, font or user-facing string. Defines where each design value lives, how widgets consume it, widget-structure rules, and accessibility basics. Zero hardcoded UI values.
---

# Forge — Flutter Design System

**Announce at start:** "I'm using the Flutter Design System skill."

Rule zero: **a widget never contains a raw design value.** Colors, sizes,
radii, durations, text styles, asset paths and user-facing strings each have
exactly one home. If the value you need doesn't exist, add it there first.

## Where things live

| Need | Add it to | Use it as |
|---|---|---|
| Standard color (primary, surface, error, outline…) | nothing — ColorScheme from seed | `context.colors.primary` / `.onPrimary` |
| Brand / semantic color (success, warning…) | `AppPalette` (light+dark values) → field on `AppColors` | `context.appColors.success` |
| Spacing / padding / gaps | `AppSpacing` | `EdgeInsets.all(AppSpacing.md)`, `Column(spacing: AppSpacing.sm)` |
| Corner radius | `AppRadius` | `BorderRadius.circular(AppRadius.md)` |
| Icon size, tap target, fixed sizes | `AppSizes` | `AppSizes.iconMd` |
| Animation timing | `AppDurations` | `AnimatedFoo(duration: AppDurations.normal, curve: Curves.easeOutCubic)` |
| Layout breakpoints | `AppBreakpoints` | `MediaQuery.sizeOf(context).width >= AppBreakpoints.medium` |
| Text style | nothing — `TextTheme` roles | `context.text.titleMedium` (tweak only with theme colors: `?.copyWith(color: context.colors.primary)`) |
| Component look (buttons, cards, inputs, app bar) | component theme in `AppTheme._build` | plain `FilledButton(...)` — no per-call `style:` |
| Image / SVG | file in `assets/images/` or `assets/icons/` → `dart run build_runner build` | `Assets.images.logo.image(width: …)`, `Assets.icons.home.svg(colorFilter: ColorFilter.mode(context.colors.onSurface, BlendMode.srcIn))` |
| Font | `assets/fonts/` + `fonts:` in pubspec → build_runner | `fontFamily: FontFamily.inter` in `AppTheme` only |
| User-facing string | `lib/l10n/app_en.arb` → `flutter gen-l10n` | `context.l10n.key` |
| Route path | `AppRoutes` | `context.push(AppRoutes.x)` |

Imports: `package:material_ui/material_ui.dart` (never the deprecated
`package:flutter/material.dart`), `core/extensions/context_x.dart`,
`core/theme/app_tokens.dart`, `gen/assets.gen.dart`.

Allowed literals in widgets: `0`, `1`, `double.infinity`, `Colors.transparent`,
`EdgeInsets.zero`, flex values, and `Icons.*`.

## Strings (.arb)

```json
"greeting": "Hello {name}",
"@greeting": { "placeholders": { "name": { "type": "String" } } },
"itemCount": "{count, plural, =0{No items} =1{1 item} other{{count} items}}",
"@itemCount": { "placeholders": { "count": { "type": "int" } } }
```
`context.l10n.greeting(user.name)`, `context.l10n.itemCount(n)`. Never build
sentences by concatenation. Keys are camelCase, named by meaning (`saveButton`,
not `blueButtonText`). Every string a user can see or hear goes here — labels,
hints, tooltips, `semanticsLabel`s, SnackBars, dialog text.

## Adding a semantic color

1. `AppPalette`: `fooLight`, `onFooLight`, `fooDark`, `onFooDark`.
2. `AppColors`: field, constructor arg, `light`/`dark` values, `copyWith`, `lerp`.
3. Use `context.appColors.foo` with `context.appColors.onFoo` for content on it.

Always pair a background with its `on*` color — that's what keeps contrast
right in dark mode.

## Widget structure

- **Extract widgets as classes**, not `Widget _buildHeader()` methods. Classes get
  `const`, their own rebuild boundary and a name in DevTools. Private classes
  (`_Header`) in the same file are fine.
- `const` constructors on every widget; `const` at every call site that allows it.
- A screen's `build` reads state and lays out sections; sections are their own widgets.
  Past ~80 lines or 4 levels of nesting, extract.
- Widgets take data in and send callbacks out (`onSelected: (id) => …`). Leaf widgets
  don't read providers; screens do.
- `build` is pure: no network calls, no creating futures/controllers, no heavy loops.
  `FutureBuilder`/`StreamBuilder` futures come from a provider, never `future: load()` inline.
- Lists: `ListView.builder` / `SliverList.builder` for anything unbounded. No
  `Column` + `.map()` over server data. No `shrinkWrap: true` inside scroll views.
- Use `MediaQuery.sizeOf(context)` / `paddingOf(context)`, not `MediaQuery.of(context).size`
  (rebuilds on every MediaQuery change). Prefer `LayoutBuilder` for adaptive layouts.
- Hide with `Visibility`/conditionals, not `Opacity(opacity: 0)`. Animate with
  `AnimatedOpacity`/`AnimatedContainer`/implicit animations before reaching for
  `AnimationController`; if you do, it's in a `State` with `SingleTickerProviderStateMixin`
  and disposed.
- Every `TextEditingController`, `ScrollController`, `FocusNode`, `AnimationController`,
  `PageController`, `StreamSubscription` created in a `State` is disposed in `dispose()`.
- After `await` in a widget: `if (!context.mounted) return;` (or `mounted` in a `State`)
  before using `context`.
- Shared design-system widgets go in `lib/core/widgets/`. Make one only for a
  repeated *composition*; for a repeated *look*, change the component theme.

## Accessibility (minimum bar)

- Tap targets ≥ `AppSizes.minTapTarget` (button themes already enforce it).
- Icon-only buttons have `tooltip: context.l10n.x` (doubles as the screen-reader label).
- Meaningful images: `semanticLabel`; decorative ones: `excludeFromSemantics: true`.
- Layouts survive text scale 2.0 — no fixed heights around text; let rows wrap.
- Never convey state by color alone (add an icon or text).

## Before finishing UI work

Check light and dark theme and text scale 2.0 (`MediaQuery(data: …textScaler: TextScaler.linear(2))`
in a widget test or the device setting), then run `forge:flutter-review`'s audit script.
