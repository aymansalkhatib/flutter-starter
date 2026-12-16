---
paths:
  - "test/**"
---
# Testing

- Mirror `lib/`: `lib/a/b/x.dart` → `test/a/b/x_test.dart`.
- Mocks with mocktail, declared in the test file:
  `class MockOrdersRepository extends Mock implements OrdersRepository {}`.
  Call `registerFallbackValue` in `setUpAll` for params matched with `any()`.
- Shared data in `test/helpers/fixtures.dart` (obviously fake values).
  Widgets: `tester.pumpApp(widget)` from `test/helpers/pump_app.dart`
  (theme + localizations).
- No network, no real storage, no `sl` in tests: construct the object under
  test with its mocks. Dio-level code: `FakeHttpAdapter` (helpers/) records
  requests and bodies, reports upload progress and honors cancellation.
- Logs stay out of test output (`test/flutter_test_config.dart`); to check
  what was logged: `final logs = captureLogs();` then `logs.text`.

## What each layer must prove

| Layer | Test |
|---|---|
| Use case with logic | the rule (`sign_in_use_case_test.dart`: trims the username) |
| Repository | mapping to entities, cache fallback, each failure path |
| Cubit, Bloc | `blocTest`: emitted states for success, failure, re-entry guard; debounced events with `wait:` |
| Body widget | each state renders the right view; retry calls the cubit |
| Router guard | public, private, `from` validation (`app_router_test.dart`) |

## End to end

`make e2e` runs `integration_test/app_smoke_test.dart` on a running
emulator or device against the real demo backend, and saves screenshots
to `build/screenshots/` (not committed). Run it before a release and after changing
navigation, the session or the network layer.

- Screenshots go through `capture(tester, name)`: it renders the app's
  `RepaintBoundary` in the test and the driver writes the PNG. Do not use
  `binding.takeScreenshot`: it crashes software-rendered emulators.
- If the emulator itself dies mid-run (`device offline`), start it with
  `-gpu host`, uninstall the app (its image cache may hold empty files
  from the crash) and run again.

## Style

- Test names state behavior: `'keeps the products on screen when a refresh fails'`.
- Arrange, act, assert separated by blank lines; one behavior per test.
- Compare `Ok` holding a list with
  `isA<Ok<List<T>>>().having((ok) => ok.value, 'value', [...])`.
