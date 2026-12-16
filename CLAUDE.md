# CLAUDE.md: flutter_starter

Flutter starter for Android and iOS: Clean Architecture (feature-first),
Cubit (Bloc when events need rules), typed go_router routes, get_it, Dio,
Hive CE, freezed, gen-l10n
(English + Arabic, RTL). Flutter 3.47 / Dart 3.13; Material comes from the
`material_ui` package.

This file is the map. Detailed rules live in `.claude/rules/` and load
automatically when you work on matching files (architecture, presentation,
state-management, domain, data, di-and-routing, design-system, assets, ux,
l10n, testing, code-style; security always); `tool/check_structure.dart` enforces
the mechanical ones. When a rule and a request conflict, say so instead of
silently picking one. Security wins over everything else.

## Commands (always through make)

| Command | When |
|---|---|
| `make setup` | after cloning: packages + generated code |
| `make gen` | after changing ARB files, assets, freezed/json classes or routes |
| `make assets` | after adding, renaming or deleting a file under `assets/` |
| `make check` | definition of done: format, analyze, structure, tests |
| `make structure` | the project rules only (fast) |
| `make feature name=orders entity=Order` | scaffold a feature, then follow `/new-feature` |
| `make screen feature=orders name=order_details` | scaffold a screen (`kind=bloc` for a Bloc), then follow `/new-screen` |
| `make integrate name=<id>` | install an integration (no name: list them), then follow `/add-<id>` |
| `make icons` / `make splash` | regenerate app icons / native launch screen from `assets/branding/` |
| `make run ENV=dev` | run the app with `env/dev.json` |
| `make e2e` | end-to-end test on a running emulator (screenshots in `build/screenshots/`) |

`make help` lists everything (builds, outdated, clean).

## Map

```
lib/
├── main.dart                 → app/bootstrap.dart
├── app/                      composition root, knows every feature
│   ├── app.dart              MaterialApp.router: theme, locale, text scaling
│   ├── bootstrap.dart        error handlers, bloc observer, DI, runApp
│   ├── di/injection.dart     opens storage, registers core + each feature
│   └── router/               app_routes.dart (typed routes), app_router.dart (guard)
├── core/                     feature-agnostic building blocks
│   ├── bloc/                 ViewStatus, safeEmit, AppBlocObserver (state diffs), event transformers
│   ├── config/env.dart       --dart-define values (env/*.json)
│   ├── domain/               Result, Failure, UseCase, PageResult, LocalFile, TransferProgress, CancelSignal
│   ├── error/                guard(), exceptions
│   ├── l10n/                 arb/, gen/ (generated), l10n.dart, failure_message, number_formatting
│   ├── logging/              AppLogger, colored console output, JSON formatter, masking, StateDiff, RouteLogger
│   ├── network/              ApiClient (JSON, upload, sendForm, download), PublicApiClient, interceptors (auth + refresh, retry, locale, network log)
│   ├── pagination/           PaginationController, PaginationState, PageRequest
│   ├── session/              SessionManager (tokens, end reason), TokenRefresher port
│   ├── settings/             AppSettingsCubit (theme mode, language)
│   ├── storage/              PreferencesStore, CacheStore (Hive), SecureStore
│   ├── theme/                AppColors (+ brandGradient), AppSpacing, AppRadius, AppDurations, AppFonts, AppTheme, app_assets.dart (generated: AppImages...)
│   ├── utils/                Validators, toLatinDigits
│   └── widgets/              design system: App* widgets (catalog in .claude/rules/design-system.md)
└── features/                 auth · products · settings · splash · not_found
test/   mirrors lib/ (+ helpers/)   integration_test/ + test_driver/   end-to-end (make e2e)
tool/   check_structure.dart, scaffold.dart, integrate.dart, assets.dart     env/   dev.json, prod.json
assets/ images/, icons/, animations/ (bundled), fonts/, branding/ (icon, splash sources)     .claude/   rules, skills, agents, hooks
```

Reference implementations: `products` (a list with `PaginationController`,
skeleton, cache fallback, route parameter, gallery, reviews; search as a
Bloc with debounce, cancelled stale requests and paged results), `auth`
(form, access and refresh tokens), `settings` (app-wide cubit, confirm
dialog, cross-feature use case), `splash` (brand entrance).

## Non-negotiables

1. **Layers**: presentation → domain ← data. Features reach each other only
   through `domain/`. `core/` never imports `app/` or `features/`.
2. **Screen anatomy**: `<screen>_screen.dart` is the only file with a
   `Scaffold` and only wires providers, listener and slots;
   `widgets/<screen>_body.dart` is required; app bar, listener, sections and
   items each get their own file.
3. **Widgets**: one public widget per file, named after the file; no private
   widget classes; no methods that return widgets.
4. **State**: one cubit (or a bloc, when events need rules) per screen;
   freezed state with one `ViewStatus` per operation; `safeEmit` in cubits;
   no UI types in either; paginated lists through `PaginationController`.
5. **Errors**: repositories wrap everything in `guard()` and return
   `Result<T>`; use cases exist for every operation; failures reach the UI
   as `failure.message(context.l10n)`.
6. **UI values**: text from `context.l10n`, colors from `context.colors`,
   styles from `context.textTheme`, sizes from `AppSpacing`/`AppRadius`;
   directional (RTL-safe) geometry only.
7. **Navigation**: typed routes only (`const SettingsRoute().go(context)`);
   access rules only in `app_router.dart`; every route private by default.
8. **Imports**: `package:flutter_starter/...` only;
   `package:material_ui/material_ui.dart`, never `flutter/material.dart`.
9. **Generated files** (`*.g.dart`, `*.freezed.dart`, `core/l10n/gen/`) are
   never edited: change the source, run `make gen`.
10. **Done** means `make check` is green, no `TODO(scaffold)` is left, new
    behavior has tests, and every new string exists in English and Arabic.

## Naming

| File | Declares | Folder |
|---|---|---|
| `<entity>.dart` | `Product` (freezed, no JSON) | `domain/entities/` |
| `<feature>_repository.dart` | `ProductsRepository` (interface) | `domain/repositories/` |
| `<verb>_<noun>_use_case.dart` | `GetProductsUseCase` + `GetProductParams` | `domain/usecases/` |
| `<name>_model.dart` | `ProductModel` (JSON, `toEntity()`) | `data/models/` |
| `<feature>_remote_data_source.dart` | interface + `...Impl` | `data/datasources/` |
| `<feature>_local_data_source.dart` | interface + `...Impl` | `data/datasources/` |
| `<feature>_repository_impl.dart` | `ProductsRepositoryImpl` | `data/repositories/` |
| `<feature>_dependencies.dart` | `registerProductsDependencies()` | `di/` |
| `<screen>_screen.dart` | `ProductsScreen` | `presentation/<screen>/` |
| `<screen>_cubit.dart`, `<screen>_state.dart` | `ProductsCubit`, `ProductsState` | `presentation/<screen>/cubit/` |
| `<screen>_bloc.dart`, `<screen>_event.dart`, `<screen>_state.dart` | `ProductsSearchBloc`, `ProductsSearchEvent` | `presentation/<screen>/bloc/` |
| `<screen>_<part>.dart` | `ProductsAppBar`, `ProductsBody`, `ProductsHeader` | `presentation/<screen>/widgets/` |
| `<entity>_card/_tile/_item.dart` | `ProductCard` (pure item) | `presentation/<screen>/widgets/` |
| `app_<name>.dart` | `AppButton` | `core/widgets/` |
| `<lib path>_test.dart` | tests | `test/` mirroring `lib/` |

Files are snake_case; classes PascalCase; ARB keys `<screenCamel><Thing>`
(`productsEmptyTitle`); cache keys `<feature>.<name>` (`products.list`).

## Workflows (skills)

| Skill | Use |
|---|---|
| `/new-feature` | a feature end to end from `make feature` |
| `/new-screen` | a screen in an existing feature from `make screen` |
| `/review` | review changes against the rules (read-only subagent) |
| `/start-project` | turn the starter into a new app (rename, env, demo cleanup) |
| `/rename-project` | package name, app names, application and bundle ids |
| `/add-language` | another UI language |
| `/upgrade-deps` | packages and SDK upgrades, step by step |
| `/add-google-sign-in` | "Continue with Google" (+ Apple's requirement) |
| `/add-push-notifications` | Firebase push, device registration, notification deep links |
| `/add-phone-otp-auth` | phone sign-in with a one-time SMS code |
| `/add-media-upload` | camera or gallery image, upload with progress and cancel |
| `/add-device-preview` | device frames, locales, text scale and screenshots while developing |

## Guardrails (hooks in .claude/settings.json)

- Edits to generated files and `pubspec.lock` are blocked with directions.
- Every edited Dart file is formatted automatically.
- When you finish a turn with Dart changes, the analyzer and
  `check_structure` run; their findings come back to you to fix.
- Secrets (`.env*`, keystores, `key.properties`) are unreadable.

## Environment notes

- Run `flutter` with `--no-version-check` (the Makefile does): the version
  check can hang on slow networks.
- `env/dev.json` points at the demo backend (dummyjson.com: login with
  access and refresh tokens, paginated products, search) with demo
  credentials; real secrets never go in `env/`.
- Debug console: `LOG_HTTP` (`none`, `basic`, `headers`, `body`: colored
  boxes, secrets masked), `LOG_BLOC` (`none`, `changes`, `all`) and
  `LOG_COLORS` in env/dev.json. Release builds never log.
- Never run a release build (`make build-*`) at the same time as another
  `flutter` command: `make check` regenerates the plugin registrant with
  dev-only plugins (`integration_test`) and breaks the release compile.
