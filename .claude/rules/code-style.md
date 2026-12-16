---
paths:
  - "lib/**"
  - "test/**"
  - "tool/**"
---
# Code style

Formatting and most mechanics are enforced by the analyzer, the format hook
and `make structure`. This file covers what tools cannot judge.

## Comments

Default to none. Write one only for a non-obvious *why* (a constraint, a
trade-off, a platform quirk). `///` docs on public APIs that other code
consumes (core services, design-system widgets, use cases). Never restate
the code; never leave commented-out code or ownerless TODOs
(`TODO(name): ...` only, and `TODO(scaffold)` never survives a feature).

## Principles

- **SRP**: one reason to change per file; split a widget or cubit that
  handles three or more concerns.
- **OCP / DIP**: extend by adding files; depend on interfaces.
- **DRY, rule of two**: extract on the second real duplication, into the
  feature's `shared/` or, when another feature needs it, into `core/`.
- **YAGNI**: build what was asked. No speculative parameters, flags,
  abstractions or empty layers.

## Anti-patterns

| Don't | Do |
|---|---|
| `catch (_) {}` or a catch that hides the error | let `guard` map it; log unexpected errors with `AppLogger.error` |
| `e.toString()` shown to users | `failure.message(context.l10n)` |
| a second `Dio`, or Dio in a data source | `ApiClient` |
| state like `navigateToHome` | navigate in the listener from a status change |
| side effects (`setState`, dialogs, navigation) in a `builder` | the listener, or the tap callback |
| `ListView(children: [...])` for long or unknown lists | `ListView.builder` / `SliverList.builder` / `SliverGrid.builder` |
| sorting or filtering inside `build` | do it in the cubit before emitting |
| `MediaQuery.of(context).size` | `MediaQuery.sizeOf(context)` (rebuilds only on size changes) |
| magic numbers | tokens, or a named `static const` |
| timers, streams, controllers left open | cancel or dispose in `close()` / `dispose()` |
| `print` / `debugPrint` | `AppLogger` |
| a flag without a removal plan | delete it, or write down when it goes |

## Naming

Names say what, not how: `ProductsRepository`, `GetProductsUseCase`,
`signOutStatus`. Booleans read as questions (`isLoading`, `hasMore`).
Methods are verbs (`load`, `submit`). No abbreviations except the
universal ones (`id`, `url`, `api`, `l10n`).
