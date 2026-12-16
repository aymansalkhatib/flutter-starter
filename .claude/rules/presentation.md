---
paths:
  - "lib/features/**/presentation/**"
  - "lib/core/widgets/**"
---
# Presentation: the screen anatomy

Every screen is built the same way, whoever writes it. Items marked [check]
are enforced by `make structure`.

## Files of one screen

```
presentation/<screen>/
├── <screen>_screen.dart          L0  route target: providers + Scaffold slots
├── cubit/<screen>_cubit.dart         state machine (optional for static screens)
├── cubit/<screen>_state.dart         its freezed state (required with a cubit)
│   or, when events need rules (state-management.md, "Cubit or Bloc"):
├── bloc/<screen>_bloc.dart, bloc/<screen>_event.dart, bloc/<screen>_state.dart
└── widgets/
    ├── <screen>_listener.dart    L0  side effects of state changes
    ├── <screen>_app_bar.dart     L1  slot: AppBar, implements PreferredSizeWidget
    ├── <screen>_body.dart        L1  slot: REQUIRED
    ├── <screen>_bottom_bar.dart  L1  slot (optional); also _fab, _drawer
    ├── <screen>_content.dart     L2  loaded layout, when the body is a state switch
    ├── <screen>_skeleton.dart    L2  loading state: the content with placeholder data in AppSkeleton
    ├── <screen>_header.dart      L2  section at the top
    ├── <screen>_<name>_section.dart  L2  titled section
    ├── <screen>_form.dart        L2  StatefulWidget owning controllers + form key
    ├── <screen>_<name>_list.dart / _grid.dart  L2  collection
    ├── <screen>_<name>_button.dart (any <screen>_* part)  L3  screen-specific part
    ├── <screen>_<name>_dialog.dart / _sheet.dart  dialog, bottom sheet
    └── <entity>_card.dart / _tile.dart / _item.dart  L3  item (pure)
```
Widgets used by several screens of one feature: `presentation/shared/widgets/`
(named for what they show: `product_price.dart`). Used by several features:
promote to `core/widgets/app_*.dart`.

## Who may do what

| Level | Scaffold | Cubit / bloc access | Navigation |
|---|---|---|---|
| L0 `<screen>_screen.dart` | the only one [check] | creates it (`BlocProvider(create: (_) => sl<XCubit>()..load())`) | is the route target |
| L0 `<screen>_listener.dart` | no | `BlocListener` + `listenWhen` [check] | after state changes |
| L1 slots, L2 sections, L3 parts | no [check] | `BlocBuilder`/`BlocSelector`, `context.read<XCubit>().action()` | on user taps |
| L3 items (`_card/_tile/_item`) | no | never [check] | never [check]: expose `onTap` |

## Rules

1. One public widget class per file, named after the file [check]. No
   private widget classes, no methods returning widgets [check]: extract a
   widget file.
2. The screen file only wires `BlocProvider`, the listener and
   `Scaffold(appBar:, body:, ...)` with slot widgets [check]:
   ```dart
   return BlocProvider(
     create: (_) => sl<OrdersCubit>()..load(),
     child: const OrdersListener(
       child: Scaffold(appBar: OrdersAppBar(), body: OrdersBody()),
     ),
   );
   ```
3. A body that loads data is only a state switch; data on screen wins so a
   failed refresh never hides it:
   ```dart
   if (state.items.isNotEmpty) return OrdersContent(items: state.items);
   return switch (state.status) {
     ViewStatus.initial || ViewStatus.loading => const OrdersSkeleton(), // or AppLoadingView
     ViewStatus.failure => AppFailureView(failure: state.failure ?? const UnexpectedFailure(), onRetry: cubit.load),
     ViewStatus.success => AppEmptyView(title: l10n.ordersEmptyTitle),
   };
   ```
   A static body is the layout: `SingleChildScrollView(padding:
   AppSpacing.screen, child: AppMaxWidth(child: Column(spacing: ...)))`.
4. Side effects (snackbar, dialog, navigation) caused by a state change live
   in `<screen>_listener.dart`. A direct reaction to a tap (open a dialog,
   go to a route) lives in the tapped widget's callback.
5. Data down, events up: sections and items receive data through their
   constructor; items expose callbacks; screen-scoped widgets call cubit
   methods with `context.read`.
6. Rebuild narrowly: `BlocSelector` or `buildWhen` for parts that need one
   field (a submit button needs `isLoading` only).
7. Forms: `<screen>_form.dart` owns `GlobalKey<FormState>`, controllers and
   focus nodes, disposes them, validates with `Validators`, and passes plain
   values to the cubit. Cubits never hold controllers.
8. Text: `context.l10n.key` [check]. Colors: `context.colors.token` [check].
   Text styles: `context.textTheme`. Spacing: `AppSpacing`. Radii:
   `AppRadius`. Durations: `AppDurations`. Name any other number as a
   `static const` in the widget.
9. RTL first [check]: `EdgeInsetsDirectional`, `AlignmentDirectional`,
   `TextAlign.start/end`, `PositionedDirectional`.
10. Navigation only with typed routes [check]: `const SettingsRoute().go(context)`,
    `ProductDetailsRoute(id: p.id).go(context)`. `go` rebuilds the stack
    from the URL; `push` keeps the current screen under the new one, for a
    screen the user should come back to with its state (search results →
    details: `ProductDetailsRoute(id: id).push<void>(context)`). No
    `Navigator.push`, no path strings. Dialogs return values with
    `Navigator.pop(context, value)` inside `*_dialog.dart` / `*_sheet.dart`
    only.
11. Use the design system first (catalog: design-system.md): `AppButton`,
    `AppTextField`, `AppSearchField`, `AppOtpField`, `AppNetworkImage`,
    `AppSkeleton`, `AppLoadingView`, `AppFailureView`, `AppEmptyView`,
    `AppSnackbar`, `AppConfirmDialog`, `AppUploadProgress`, `AppMaxWidth`.
12. Lists: builders (`ListView.builder`, `SliverList.builder`,
    `SliverGrid.builder`) for long or unknown lists; sort and filter in the
    cubit, never in `build`. Paginated lists: the state holds a
    `PaginationState<T>` kept by a `PaginationController` (state-management
    rules); the body shows the skeleton while `isFirstLoad`, the failure
    view when `hasFailedEmpty`, the empty view when `isEmpty`, else the
    list inside `AppInfiniteScroll` (calls `loadMore`) with
    `AppLoadMoreFooter(status: nextPageStatus, onRetry: retry)` as its last
    sliver (see `ProductsBody`, `ProductsSearchResults`). Loading states: a
    `<screen>_skeleton.dart` that renders the content with placeholder data
    inside `AppSkeleton` (the only file allowed to hold literal placeholder
    text). UX rules (hierarchy, color, motion, forms) are in `ux.md`.
13. Accessibility: `tooltip` on every `IconButton`, `semanticLabel` on
    meaningful images, `Semantics(header: true)` on section titles, no fixed
    heights around text (text scales up to 2x; test a screen at 2x).
14. Import `package:material_ui/material_ui.dart`, never
    `package:flutter/material.dart` [check].

## Before writing a screen

List its parts first: which slots (app bar, body, bottom bar, FAB), which
sections, which items, which dialogs, which states (loading, empty, failure,
content). Map each to a file name from the table above, then build top-down:
screen → slots → sections → items.
