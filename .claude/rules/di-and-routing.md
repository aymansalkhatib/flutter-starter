---
paths:
  - "lib/app/**"
  - "lib/features/**/di/**"
---
# Dependency injection and routing

## DI (get_it, `sl` from `core/di/service_locator.dart`)

- `lib/app/di/injection.dart` is the composition root: opens storage,
  restores the session, registers core services, then calls one
  `register<Feature>Dependencies()` per feature [check].
- A feature's `di/<feature>_dependencies.dart`, one statement per line,
  grouped `// Data`, `// Domain`, `// Presentation`:
  ```dart
  sl.registerLazySingleton<OrdersRepository>(() => OrdersRepositoryImpl(remote: sl()));
  sl.registerLazySingleton<GetOrdersUseCase>(() => GetOrdersUseCase(sl()));
  sl.registerFactory<OrdersCubit>(() => OrdersCubit(getOrders: sl()));
  sl.registerFactoryParam<OrderDetailsCubit, int, void>(
    (id, _) => OrderDetailsCubit(orderId: id, getOrder: sl()));
  ```
- Lifetimes: data sources, repositories, use cases → `registerLazySingleton`;
  cubits and blocs → `registerFactory` / `registerFactoryParam` [check], every one
  registered [check]. Register against the interface type.
- `sl` is used only in DI files and in screen files (`BlocProvider.create`).

## Routing (go_router + go_router_builder)

- Every screen has one typed route in `lib/app/router/app_routes.dart`
  [check]. After editing it, run `make gen` (regenerates `app_routes.g.dart`).
- Nest a route under the screen the user returns to, so `.go()` builds the
  back stack. Most routes are children of the home route `/`.
- Path parameters are required constructor fields (`products/:id` →
  `final int id`); optional fields become query parameters.
- Navigate with the route object: `ProductDetailsRoute(id: id).go(context)`.
  Use `.push<T>()` to await a result, or to keep the current screen and its
  state under the new one (search results → details).
- Access control lives only in `app_router.dart`. Every route is private
  unless listed in `_publicPaths` (open to all) or `_guestPaths` (the
  sign-in flow: open only without a session; a session sends the user on).
  Sign-in and sign-out never navigate: the router re-runs `redirectFor`
  when `SessionManager` notifies. `from` is accepted only as an in-app
  location and is never carried across a session end (tested in
  `app_router_test.dart`).
- Personal data (a phone number) travels as the route's `$extra`, never in
  the path or query.
- Unknown locations render `NotFoundScreen` (`errorBuilder`).

## App shell

`app.dart` builds `MaterialApp.router` from `AppSettingsCubit` (theme,
language), clamps text scaling (0.85-2x). `bootstrap.dart` installs error
handlers and the bloc observer before `configureDependencies`. Keep both
free of feature code.
