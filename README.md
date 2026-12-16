# Flutter Starter

A production-ready starting point for Flutter apps on Android and iOS. One
architecture, applied the same way everywhere and checked by a tool, so
that people and AI agents can add features quickly without the codebase
drifting.

![Flutter](https://img.shields.io/badge/Flutter-3.47+-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13+-0175C2?logo=dart&logoColor=white)
![Platforms](https://img.shields.io/badge/Android_%7C_iOS-3DDC84?logo=android&logoColor=white)
![State](https://img.shields.io/badge/flutter__bloc-Cubit-13B9FD)
![Claude Code](https://img.shields.io/badge/Claude_Code-rules_%C2%B7_skills_%C2%B7_hooks-D97757?logo=claude&logoColor=white)

## What you get

- **Clean Architecture, feature-first.** `domain` (pure Dart), `data`
  (models, data sources, repositories) and `presentation` per feature, with
  one dependency direction. Repositories return `Result<T>`; exceptions
  become typed `Failure`s in one place (`guard`).
- **A strict screen anatomy.** Every screen is a screen file (the only
  `Scaffold`), slots (app bar, body), sections and items, one widget per
  file. The same names and levels everywhere.
- **Enforced, not just documented.** `tool/check_structure.dart` checks
  folders, file names, the screen anatomy, the layer rules, hardcoded text
  and colors, RTL-safe geometry and DI/route wiring.
- **Scaffolding.** `make feature` and `make screen` generate code that
  already follows the rules and is wired into DI, the router and the ARB
  files.
- **Ready for AI agents.** `CLAUDE.md`, path-scoped rules, workflow skills,
  a reviewer subagent and hooks for Claude Code (see below).
- **The usual day-one needs.** A Dio client that renews expired tokens
  once for all concurrent requests, retries reads after network errors,
  uploads files and forms with progress and cancel, and downloads;
  colored debug logs of every HTTP call (secrets masked), every state
  change (field by field) and every navigation; session handling with
  secure token storage; route guard; Hive cache; a `PaginationController`
  for paged lists; search as you type (a Bloc with debounce); skeleton
  loading; an OTP field; light and dark themes from design tokens; English
  and Arabic with right-to-left layout; asset constants generated from
  `assets/`; app icon and native launch screen generation; environment
  files; release signing and obfuscation.
- **Integrations on demand.** `make integrate name=<id>` installs Google
  sign-in, Firebase push notifications, phone sign-in with OTP, media
  upload, or Device Preview: packages, code wired into the architecture,
  platform settings and tests, plus a skill that explains the console and
  backend steps.
- **Verified.** 166 unit, widget and router tests, an end-to-end test on
  an emulator (`make e2e`), and CI that runs `make check` on every push.

The demo features run against [DummyJSON](https://dummyjson.com), so the
whole stack works right after cloning: sign-in with access and refresh
tokens, a paginated product catalog with skeleton loading, search as you
type, details with an image gallery and reviews, settings (theme, language,
sign-out) and an offline cache.

## Getting started

Requirements: Flutter 3.47+ (Dart 3.13+), Android SDK and/or Xcode, `make`.

```bash
git clone https://github.com/aymansalkhatib/flutter-starter.git
cd flutter-starter
make setup          # packages + generated code
make run            # runs with env/dev.json
```

The demo sign-in form is prefilled from `env/dev.json` (a public DummyJSON
test account).

## Commands

| Command | What it does |
|---|---|
| `make setup` | fetch packages and generate code |
| `make gen` | regenerate l10n, asset constants, freezed, json and typed-route code |
| `make assets` | regenerate `AppImages`/`AppIcons` after changing `assets/` |
| `make check` | format check, analyzer, structure rules, tests |
| `make feature name=orders entity=Order` | scaffold a feature |
| `make screen feature=orders name=order_details` | scaffold a screen (`kind=bloc` for a Bloc) |
| `make integrate name=<id>` | install an integration (no name: list) |
| `make icons` / `make splash` | regenerate the app icon / native launch screen |
| `make run ENV=dev` | run with `env/<ENV>.json` |
| `make e2e` | end-to-end test on a running emulator, with screenshots |
| `make build-apk` / `build-aab` / `build-ios` | obfuscated release builds |
| `make help` | everything else |

## Project structure

```
lib/
├── main.dart
├── app/            bootstrap, DI composition root, router, root widget
├── core/           shared building blocks (network, logging, pagination,
│                   storage, session, theme, l10n, design-system widgets,
│                   error handling)
└── features/
    └── <feature>/
        ├── domain/         entities · repository interfaces · use cases
        ├── data/           models · data sources · repository impls
        ├── presentation/   <screen>/ (screen, cubit/ or bloc/, widgets/) · shared/
        └── di/             <feature>_dependencies.dart
test/   mirrors lib/
tool/   check_structure.dart · scaffold.dart · integrate.dart · assets.dart
assets/ images/ · icons/ · animations/ · fonts/ · branding/
env/    dev.json · prod.json
```

## Architecture

```
Widget ──▶ Cubit ──▶ UseCase ──▶ Repository (interface, domain)
   ▲         │                          ▲
   └─ state ─┘                          │ implements
                         RepositoryImpl (data) ── guard() ──▶ remote / local data sources
```

- Presentation depends on domain; data implements domain; domain depends on
  nothing. Features talk to each other only through `domain/`.
- One use case per operation; one cubit per screen; one widget per file.
- Cubit states are freezed classes with one `ViewStatus` per operation,
  so a refresh keeps the data on screen.
- Navigation uses typed routes (`go_router_builder`); access control lives
  only in `app_router.dart`. Signing in or out never navigates by hand: the
  router reacts to the session.

## Screen anatomy

```
presentation/products/
├── products_screen.dart        BlocProvider → listener → Scaffold(slots)
├── cubit/products_cubit.dart · products_state.dart
└── widgets/
    ├── products_listener.dart  side effects (snackbars, navigation)
    ├── products_app_bar.dart   slot
    ├── products_body.dart      slot: loading / failure / empty / content
    ├── products_content.dart   the loaded layout
    ├── products_header.dart    section
    ├── products_grid.dart      section
    └── product_card.dart       item: data in, tap out, no cubit
```

The full rules are in [.claude/rules/presentation.md](.claude/rules/presentation.md).

## Adding a feature

```bash
make feature name=orders entity=Order   # domain → data → presentation, wired
make gen
make structure                          # lists the TODO(scaffold) to finish
make check
```

The generated feature compiles and runs; `TODO(scaffold)` markers show the
decisions left to make (fields, endpoint, translations). `make check` fails
until they are resolved.

## Integrations

| Id | What you get | Skill |
|---|---|---|
| `google-sign-in` | "Continue with Google" on the sign-in screen, backend token exchange | `/add-google-sign-in` |
| `push-notifications` | Firebase messaging, foreground notifications, device registration tied to the session, notification deep links | `/add-push-notifications` |
| `phone-otp-auth` | phone sign-in: number screen, 6-digit code screen with paste, SMS autofill and resend countdown | `/add-phone-otp-auth` |
| `media-upload` | camera or gallery picking, upload with a progress bar and cancel | `/add-media-upload` |
| `device-preview` | device frames, locales, text scale and screenshots while developing (`make preview`) | `/add-device-preview` |

Each installs with `make integrate name=<id>`: it adds the packages, copies
code that follows the project rules (with tests), wires DI, routes,
platform settings and translations, and lists what needs a person
(consoles, keys, backend endpoints). The installer refuses to overwrite
anything and changes nothing if the project has drifted.

## Branding

Replace the PNGs in `assets/branding/` (sizes are documented in
`flutter_launcher_icons.yaml` and `flutter_native_splash.yaml`), set the
colors in `AppColors` and the splash configuration, then run `make icons`
and `make splash`. Images used by the app go in `assets/images/` (rules:
snake_case names, under 500 KB) and are read through the generated
`AppImages` constants (`make assets`).

## Working with Claude Code

| Piece | Purpose |
|---|---|
| [`CLAUDE.md`](CLAUDE.md) | project map, commands, non-negotiables, naming |
| [`.claude/rules/`](.claude/rules) | detailed rules, loaded only for matching paths (architecture, presentation, state, domain, data, DI and routing, design system, assets, UX, l10n, testing, code style, security) |
| [`.claude/skills/`](.claude/skills) | workflows: `/new-feature`, `/new-screen`, `/review`, `/start-project`, `/rename-project`, `/add-language`, `/upgrade-deps`, and the five `/add-<integration>` skills |
| [`.claude/agents/code-reviewer.md`](.claude/agents/code-reviewer.md) | read-only reviewer used by `/review` |
| [`.claude/settings.json`](.claude/settings.json) | permissions for the project commands, secrets unreadable, and hooks |

The hooks block edits to generated files, format every edited Dart file, and
run the analyzer and the structure check before Claude ends a turn, sending
any finding back to it. Start a new app from this template with
`/start-project`.

## Debug console

Debug builds print what the app does, in color, in the IDE's debug console
and the `flutter run` terminal (release builds print nothing):

```
11:14:51.380 BLOC  ◆ SignInCubit
                   status: initial → loading
11:14:52.458 HTTP  ┌─ → GET #2 https://dummyjson.com/auth/products?limit=10&skip=0
                   ├─ Headers
                   │ Authorization: Bearer ••••••
                   └─
11:14:53.033 ROUTE → /products/3
```

Set the detail in `env/dev.json`: `LOG_HTTP` (`none`, `basic`, `headers`,
`body`), `LOG_BLOC` (`none`, `changes`, `all`), `LOG_COLORS`. Tokens,
passwords, codes and cookies are always masked.

## Environments and secrets

Build-time values come from `env/<name>.json` through
`--dart-define-from-file` and are read in `lib/core/config/env.dart`.
Everything compiled into an app can be extracted, so these files hold
configuration, never secrets. Local overrides go in `env/*.local.json`
(git-ignored).

Release signing for Android reads `android/key.properties` (git-ignored):

```properties
storeFile=/absolute/path/to/upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Without it, release builds are signed with the debug key so that
`flutter run --release` still works locally.

## Localization

ARB files in `lib/core/l10n/arb/` are the source of truth (`app_en.arb` is
the template). Widgets read text with `context.l10n.key`; numbers and money
go through `context.formatDecimal` and `context.formatCurrency`. Arabic uses
right-to-left layout automatically, and all geometry is directional. Add a
language with `/add-language`.

## Tech stack

flutter_bloc · bloc_concurrency · go_router + go_router_builder · get_it · dio · hive_ce ·
flutter_secure_storage · freezed · json_serializable · cached_network_image ·
skeletonizer · pinput · intl · material_ui · flutter_launcher_icons ·
flutter_native_splash · bloc_test · mocktail · integration_test

## Author

**Ayman Al-Khatib** · [@aymansalkhatib](https://github.com/aymansalkhatib)

Issues and pull requests are welcome.
