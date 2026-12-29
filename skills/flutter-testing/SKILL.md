---
name: flutter-testing
description: Use when writing or fixing tests in a Flutter app on Forge's stack — Riverpod notifier unit tests with ProviderContainer.test, hand-written repository fakes, repository tests with mocked Dio, widget tests via pumpApp, integration tests. Defines what each feature must test.
---

# Forge — Flutter Testing

**Announce at start:** "I'm using the Flutter Testing skill."

## Required per feature

| Layer | Test | Tool |
|---|---|---|
| Repository | JSON parsing + each `AppException` mapping it can produce | `mocktail` mock of `Dio` |
| Each notifier/controller | success, error, and state after actions | `ProviderContainer.test` + fake repository |
| Each screen | data, loading, error(+retry), empty | `tester.pumpApp` + fake repository |
| Critical journeys (login, checkout…) | 1 happy path each | `integration_test` |

Mirror `lib/` under `test/` (`test/features/todos/...`). Run with `flutter test`;
coverage with `flutter test --coverage`.

## Fakes over mocks for your own code

```dart
class FakeTodoRepository implements TodoRepository {
  FakeTodoRepository({this.todos = const [], this.error});

  List<Todo> todos;
  Exception? error;

  @override
  Future<List<Todo>> fetchTodos() async {
    if (error case final e?) throw e;
    return todos;
  }

  @override
  Future<Todo> addTodo(String title) async {
    if (error case final e?) throw e;
    final todo = Todo(id: '${todos.length + 1}', title: title);
    todos = [...todos, todo];
    return todo;
  }
}
```
One fake per repository, in `test/features/<feature>/`. Use `mocktail` only
for third-party types you can't fake sensibly (`Dio`, Firebase, platform plugins).

## Notifier tests

```dart
late FakeTodoRepository repo;
late ProviderContainer container;

setUp(() {
  repo = FakeTodoRepository(todos: [const Todo(id: '1', title: 'Milk')]);
  container = ProviderContainer.test(          // auto-disposed after each test
    retry: (_, _) => null,                     // no auto-retry: errors show immediately
    overrides: [todoRepositoryProvider.overrideWithValue(repo)],
  );
});

test('loads todos', () async {
  // listen keeps an autoDispose provider alive for the test
  final sub = container.listen(todoListProvider.future, (_, _) {});
  expect(await sub.read(), [const Todo(id: '1', title: 'Milk')]);
});

test('surfaces repository errors', () async {
  repo.error = const NetworkException();
  final sub = container.listen(todoListProvider.future, (_, _) {});
  await expectLater(sub.read(), throwsA(isA<NetworkException>()));
  expect(container.read(todoListProvider).error, isA<NetworkException>());
});

test('submit failure sets AsyncError and returns false', () async {
  container.listen(addTodoProvider, (_, _) {});   // keep action controller alive
  repo.error = const ValidationException();
  final ok = await container.read(addTodoProvider.notifier).submit('');
  expect(ok, isFalse);
  expect(container.read(addTodoProvider).error, isA<ValidationException>());
});
```
Pitfalls:
- Reading an `.autoDispose` provider with only `container.read` lets it dispose mid-test → always `container.listen` first.
- A provider's own error comes through `.future` unwrapped; an error from a failed *dependency* is a `ProviderException` (from `package:flutter_riverpod/misc.dart`).
- Without `retry: (_, _) => null`, error tests wait on Riverpod's retry backoff.

## Repository tests (mock Dio)

```dart
class _MockDio extends Mock implements Dio;   // Dart 3.14 empty body

test('maps 404 to NotFoundException', () async {
  final dio = _MockDio();
  final options = RequestOptions(path: '/todos');
  when(() => dio.get<List<dynamic>>(any())).thenThrow(
    DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: options, statusCode: 404),
    ),
  );
  await expectLater(TodoRepository(dio).fetchTodos(), throwsA(isA<NotFoundException>()));
});
```
Also test one successful parse with a realistic JSON fixture.

## Widget tests

```dart
testWidgets('shows error with retry', (tester) async {
  final repo = FakeTodoRepository(error: const NetworkException());
  await tester.pumpApp(
    const TodoListScreen(),
    overrides: [todoRepositoryProvider.overrideWithValue(repo)],
  );
  await tester.pumpAndSettle();
  expect(find.byType(FilledButton), findsOneWidget);

  repo.error = null;
  await tester.tap(find.byType(FilledButton));
  await tester.pumpAndSettle();
  expect(find.text('Nothing to do yet.'), findsOneWidget);
});
```
- `pumpApp` (`test/helpers/pump_app.dart`) supplies theme, l10n, `ProviderScope` and disables retry.
- Find by type, key or the English string from `app_en.arb`; give widgets a `Key` when text is ambiguous.
- Screens that call `context.push/go/pop` need a router: wrap in `MaterialApp.router`
  with a `GoRouter` whose `initialLocation` shows the screen, and assert the destination.
- Check dark theme and large text for key screens (`theme: AppTheme.dark`,
  `MediaQuery(data: MediaQueryData(textScaler: TextScaler.linear(2)), …)`) — no overflow errors.

## Integration tests

`flutter pub add dev:integration_test --sdk=flutter`, tests in `integration_test/`,
run with `flutter test integration_test --dart-define-from-file=env/dev.json`.
Override the repository providers in `ProviderScope` to point at fakes or a
staging backend — never production.

## Rules

- No real network, Firebase, or timers in unit/widget tests.
- No `sleep`/fixed delays — `pumpAndSettle` or `pump(duration)`.
- Each test sets up its own state; no order dependence.
- A bug fix starts with a failing test that reproduces it.
