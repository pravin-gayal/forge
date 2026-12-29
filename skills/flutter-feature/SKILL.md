---
name: flutter-feature
description: Use when adding or changing a feature in a Flutter app that follows Forge's setup — layering (domain/data/presentation), Riverpod 3 providers and notifiers, repositories over dio, error flow, navigation. Defines where code goes and the Riverpod rules.
---

# Forge — Flutter Feature

**Announce at start:** "I'm using the Flutter Feature skill."

Assumes the `forge:flutter-setup` baseline (`lib/core/...`). UI rules live in
`forge:flutter-design-system`; tests in `forge:flutter-testing`. A feature is
not done until its tests exist and `flutter analyze` + `flutter test` pass.

## Checkpoint (state before writing code)

```
Feature: <name>   Screens: <list>   Endpoints: <list>
Read state (AsyncNotifier): <providers>   Actions (one controller each): <list>
New strings / tokens / assets / routes: <list>
```

## Structure

```
lib/features/<feature>/
  domain/        freezed models (+ pure logic). No Flutter, dio or Riverpod imports.
  data/          <feature>_repository.dart (+ provider). Talks to dio. Returns domain models.
  presentation/  <screen>_screen.dart, <name>_controller.dart, widgets/
```
Dependency direction: presentation → data → domain. Never the reverse.
`presentation/` never imports `dio`. `domain/` never imports `material_ui`.
Code shared by 2+ features moves to `lib/core/`. Features never import each
other's `data/` or `presentation/`; share via a provider in `core/` if needed.
Add a separate data source class only when a repository combines sources
(remote + cache); otherwise the repository calls dio directly.

## 1. Model (domain)

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'todo.freezed.dart';
part 'todo.g.dart';

@freezed
abstract class Todo with _$Todo {
  const factory Todo({
    required String id,
    required String title,
    @Default(false) bool completed,
  }) = _Todo;

  factory Todo.fromJson(Map<String, dynamic> json) => _$TodoFromJson(json);
}
```
Unions: `@freezed sealed class X` + `switch` (no `when`/`map`). snake_case API →
`@JsonKey(name: 'created_at')`, or project-wide `field_rename: snake` in `build.yaml`.
After model changes: `dart run build_runner build` (or `watch`).
Add a separate DTO only when the API shape genuinely differs from what the UI needs.

## 2. Repository (data)

```dart
final todoRepositoryProvider = Provider<TodoRepository>(
  (ref) => TodoRepository(ref.watch(dioProvider)),
);

class TodoRepository {
  new(this._dio);

  final Dio _dio;

  Future<List<Todo>> fetchTodos() => guardRequest(() async {
    final response = await _dio.get<List<dynamic>>('/todos');
    return response.data!
        .map((json) => Todo.fromJson(json as Map<String, dynamic>))
        .toList();
  });

  Future<Todo> addTodo(String title) => guardRequest(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/todos',
      data: {'title': title},
    );
    return Todo.fromJson(response.data!);
  });
}
```
- Every dio call goes through `guardRequest` → callers only ever see `AppException`.
- Concrete class, no abstract interface: tests `implements TodoRepository` and override the provider.
- Paths relative to `Env.apiBaseUrl`. No `BuildContext`, no UI types.

## 3. Read state: `AsyncNotifier` (presentation)

```dart
final AsyncNotifierProvider<TodoListController, List<Todo>> todoListProvider =
    AsyncNotifierProvider.autoDispose<TodoListController, List<Todo>>(
      TodoListController.new,
    );

class TodoListController extends AsyncNotifier<List<Todo>> {
  @override
  Future<List<Todo>> build() => ref.watch(todoRepositoryProvider).fetchTodos();
}
```
Parameterised (detail by id): `AsyncNotifierProvider.autoDispose.family<C, T, String>(C.new)`
with the argument taken in the notifier's constructor (`C(this.id)`).
Read-only with no methods? A `FutureProvider.autoDispose` is fine.

## 4. Actions: one controller per user action

```dart
final AsyncNotifierProvider<AddTodoController, void> addTodoProvider =
    AsyncNotifierProvider.autoDispose<AddTodoController, void>(
      AddTodoController.new,
    );

class AddTodoController extends AsyncNotifier<void> {
  @override
  void build() {}

  /// Returns true on success so the screen can navigate.
  Future<bool> submit(String title) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(todoRepositoryProvider).addTodo(title),
    );
    if (!ref.mounted) return false;
    state = result;
    if (result.hasError) return false;
    ref.invalidate(todoListProvider);
    return true;
  }
}
```
Why separate: a failed "add" must show a SnackBar, not replace the list with
a full-screen error. The list stays its own `AsyncValue`.

## 5. Screen

```dart
class TodoListScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todoListProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.todosTitle)),
      body: todos.when(
        data: (items) => items.isEmpty
            ? Center(child: Text(context.l10n.todosEmpty))
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, i) => TodoTile(todo: items[i]),
              ),
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(todoListProvider),
        ),
      ),
    );
  }
}
```
Action screen (form): `ConsumerStatefulWidget` owning the `TextEditingController`
(disposed in `dispose`), plus:
```dart
ref.listen(addTodoProvider, (_, next) {
  if (next case AsyncError(:final error)) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errorMessage(context.l10n, error))),
    );
  }
});
final isSaving = ref.watch(addTodoProvider).isLoading;
// button: onPressed: isSaving ? null : _submit
// _submit: final ok = await ref.read(addTodoProvider.notifier).submit(text);
//          if (ok && mounted) context.pop();
```
Use `.when(...)`, not a `switch` on `AsyncValue`: `.when` keeps showing data
during a refresh; a naive switch flashes the loader.

## Riverpod rules

| Do | Never |
|---|---|
| `ref.watch` in `build` | `ref.read` in `build` (stale UI) |
| `ref.read` in callbacks / notifier methods | `ref.watch` inside callbacks |
| `ref.listen` for side effects (SnackBar, dialog, navigation) | Side effects in `build` or inside notifiers |
| `.autoDispose` for anything screen-scoped | Global keep-alive state for screen data |
| `if (!ref.mounted) return;` after every `await` before touching `state` | Setting `state` after an await unchecked |
| `ref.watch(p.select((s) => s.field))` to narrow rebuilds | Watching a large object for one field |
| `ref.invalidate(p)` to refresh after a mutation | Manually patching another provider's state |
| `ref.onDispose` for subscriptions, timers, controllers made in providers | Leaking `StreamSubscription`s |
| `setState` / `StatefulWidget` for ephemeral UI state (text field, tab, expansion) | A provider for purely local widget state |
| Notifiers expose state + methods only | `BuildContext`, `GoRouter`, `ScaffoldMessenger` in notifiers/repositories |
| `flutter_riverpod/flutter_riverpod.dart` (+ `misc.dart` for `Override`, `ProviderException`) | `legacy.dart` (`StateProvider`, `StateNotifierProvider`, `ChangeNotifierProvider`) |

Riverpod 3 retries failed providers automatically; `retryPolicy` in
`lib/core/errors/` limits that to `NetworkException`. Errors that come through
a failed *dependency* arrive wrapped in `ProviderException`;
`errorMessage()` and the crash observer already unwrap it.

## Errors

- Repositories throw `AppException` subtypes only (via `guardRequest`).
- Notifiers don't catch — `AsyncNotifier.build` failures become `AsyncError`;
  actions use `AsyncValue.guard`.
- UI turns any error into text with `errorMessage(context.l10n, error)` only.
- A new failure kind = new `AppException` subclass + a case in `errorMessage`
  + an `.arb` string. Set `shouldReport` true only for bugs/outages.
- Never show `error.toString()` to users. Never log request/response bodies outside debug.

## Navigation

- Add the path to `AppRoutes` and a `GoRoute` in `lib/app/router.dart`.
  Path params: `'/todos/:id'` + a helper `static String todo(String id) => '/todos/$id';`.
- `context.go` (replace stack), `context.push` (add, can return a result), `context.pop`.
- No `Navigator.push`/`MaterialPageRoute`. Bottom tabs: `StatefulShellRoute.indexedStack`.
- Auth gate: `redirect` + `refreshListenable`; read session with `ref.read` inside `redirect`.

## Done checklist

- [ ] Layers respected; no `dio` in presentation, no Flutter in domain
- [ ] All strings in `.arb`, no literals/colors/sizes in widgets (`forge:flutter-design-system`)
- [ ] Loading, error (with retry), empty, and data states all rendered
- [ ] Every controller created in a `State` is disposed
- [ ] Tests per `forge:flutter-testing`
- [ ] `dart run build_runner build && flutter analyze && flutter test` — clean, output shown
