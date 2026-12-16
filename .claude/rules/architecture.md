---
paths:
  - "lib/**"
  - "test/**"
---
# Architecture

Clean Architecture, feature-first. Three layers per feature, one dependency
direction: **presentation → domain ← data**. `make structure` enforces the
items marked [check].

## Where code goes

| Code | Place |
|---|---|
| App wiring (DI, router, root widget, startup) | `lib/app/` |
| Used by 2+ features, knows no feature | `lib/core/` |
| One business capability (auth, products, orders) | `lib/features/<feature>/` |

```
lib/features/<feature>/
├── domain/          pure Dart: entities, repository interfaces, use cases
├── data/            models (JSON), data sources (API, cache), repository impls
├── presentation/    screens (one folder each) + shared/widgets/
└── di/<feature>_dependencies.dart
```
A feature contains only the layers it needs (`not_found` is presentation only).

## Dependency rule [check]

- `core/` never imports `app/` or `features/`.
- `domain/` imports only Dart, `core/domain`, and `freezed_annotation`.
- `data/` never imports `presentation/`, widgets or bloc.
- `presentation/` never imports `data/`, Dio, Hive, `core/network` or
  `core/storage`: it reaches data through use cases.
- A feature imports another feature **only through its `domain/`**
  (settings uses `auth/domain/usecases/sign_out_use_case.dart`), and imports
  only `app/router/app_routes.dart` from `app/`.

## Flow of one action

```
Widget → Cubit.method() → UseCase(params) → Repository (interface, domain)
       ← state (safeEmit) ← Result<T>     ← RepositoryImpl (data): guard(() => remote/local)
```
- Repositories and use cases return `Result<T>` (`Ok`/`Err(Failure)`) and
  never throw. `guard()` turns exceptions into typed `Failure`s.
- Cubits switch on `Result`, store `Failure` in state; widgets show it with
  `failure.message(context.l10n)`.

## Principles applied

- **SRP**: one use case per operation, one widget per file, one cubit per
  screen.
- **OCP**: new failure kinds, features and screens are added, not patched in.
- **DIP**: presentation and domain depend on interfaces (`XRepository`,
  `XRemoteDataSource`); `get_it` injects implementations.
- **ISP**: small interfaces per data source and repository.
- Patterns: Repository, Use Case (Command), Result (Either), Factory (DI
  factories for cubits), Observer (bloc streams, `SessionManager` as
  `ChangeNotifier`), Facade (`ApiClient` over Dio), Strategy (cache-fallback
  in repositories).

## Never

- Business logic in widgets, or UI types in cubits and below.
- A "utils" dump: put helpers where they belong (`core/l10n`, `core/utils`
  only for feature-agnostic helpers).
- Editing generated files (`*.g.dart`, `*.freezed.dart`, `core/l10n/gen/`):
  edit the source, run `make gen`.
- Relative imports in `lib/`: always `package:flutter_starter/...`.
