---
name: new-screen
description: Add a screen to an existing feature following the strict screen anatomy (screen, slots, sections, items, listener), wired into DI and the typed router. Use when asked for a new page, details screen, form or step of a flow.
argument-hint: <feature> <screen_snake_case> [what the screen shows]
---

# New screen: $ARGUMENTS

## 1. Plan the anatomy before writing code

Write this plan in your reply, then follow it:
- **Route**: path, parameters (`:id`), parent (where Back returns), public or
  private (private unless it must work signed out).
- **State**: data fields, one `ViewStatus` per operation, the actions (verbs)
  and the use cases they call. A paginated list: a `PaginationState<T>`
  field and a `PaginationController` (state-management rules).
- **Cubit or Bloc**: a Cubit, unless the events need rules (search as you
  type, latest-wins, ignore repeats, a queue): then a Bloc (table in
  `.claude/rules/state-management.md`). Say which and why.
- **Slots**: app bar, body (always), bottom bar, FAB.
- **Parts**: sections (L2), items (L3), dialogs/sheets, with the file name
  of each from the table in `.claude/rules/presentation.md`.
- **Side effects**: what the listener does on which status change.

## 2. Generate

```
make screen feature=<feature> name=<screen>            # Cubit
make screen feature=<feature> name=<screen> kind=bloc  # Bloc + events
```
Creates the screen, cubit (or bloc and events), state, app bar and body;
registers its factory; adds a typed route under home and a `<screen>Title`
key.

## 3. Shape it

- **Parameters**: add the field to the route class in
  `lib/app/router/app_routes.dart` (`final int id;` for `:id` in the path),
  pass it to the screen constructor, and register the cubit with
  `registerFactoryParam` (see `ProductDetailsRoute` / `ProductDetailsCubit`).
  Move the route under its real parent when Back should not go home.
- **Cubit**: inject use cases (`required this._getOrder`), add the actions,
  `safeEmit` only.
- **Bloc**: one event factory per action, each handler with its
  transformer (`debounceRestartable`, `restartable`, `droppable`,
  `sequential`); see `ProductsSearchBloc`.
- **Body**: a state switch when the screen loads data (loading, failure,
  empty, `<screen>_content.dart`); otherwise the layout itself.
- **Parts**: one file each; items stay pure (data in, callbacks out).
- **Listener**: `<screen>_listener.dart` when state changes cause
  snackbars, dialogs or navigation.
- `make gen` after changing routes or freezed state.

## 4. Done

Cubit (or bloc) test and body widget test added, translations done,
`make check` green, no `TODO(scaffold)` left.
