---
paths:
  - "lib/**/cubit/**"
  - "lib/**/bloc/**"
  - "lib/core/bloc/**"
  - "lib/core/pagination/**"
  - "lib/core/settings/**"
---
# State management (Cubit by default, Bloc when events need rules)

## Cubit or Bloc

Start with a **Cubit**: methods in, states out. Most screens are a form, a
list, a details page; a Cubit says it in the fewest lines.

Use a **Bloc** when the *events themselves* need rules, which only a
Bloc's event transformers give (`core/bloc/event_transformers.dart`):

| The screen needs... | Transformer | Example |
|---|---|---|
| wait for a pause, then only the latest input | `debounceRestartable(d)` | search as you type (`ProductsSearchBloc`) |
| the latest request wins, older ones cancelled | `restartable()` | switching filters or tabs quickly |
| ignore repeats while one runs | `droppable()` | "load more", a pay button |
| one at a time, in order | `sequential()` | a cart or a queue of writes |
| a stream of outside events (socket, location) | `emit.forEach` | live prices, chat |

If none applies, a Bloc only adds event classes: use a Cubit. Never both
in one screen [check].

## Shape

- One cubit or bloc per screen [check]:
  - Cubit: `presentation/<screen>/cubit/<screen>_cubit.dart` + `<screen>_state.dart`;
  - Bloc: `presentation/<screen>/bloc/<screen>_bloc.dart` + `<screen>_event.dart` + `<screen>_state.dart`.
  Registered with `registerFactory` (or `registerFactoryParam` when it needs
  an argument) [check], provided by the screen's `BlocProvider`, closed with
  it. `make screen ... kind=bloc` generates the Bloc files.
- One state class, freezed:
  ```dart
  @freezed
  abstract class OrdersState with _$OrdersState {
    const factory OrdersState({
      @Default(ViewStatus.initial) ViewStatus status,      // loading the screen
      @Default(ViewStatus.initial) ViewStatus deleteStatus, // one per operation
      @Default(<Order>[]) List<Order> items,                // data stays beside it
      Failure? failure,
    }) = _OrdersState;
  }
  ```
  No sealed state hierarchies: a refresh must keep showing the old data.
- Bloc events: one freezed sealed class, a factory per user action or
  outside signal, named in the past tense or as a request:
  `ProductsSearchEvent.queryChanged(text)`, `.nextPageRequested()`,
  `.retried()`.
- App-wide state lives in `core/` (`AppSettingsCubit`: theme and language),
  provided above `MaterialApp` and registered as a singleton.

## Cubit methods

```dart
Future<void> load() async {
  if (state.status.isLoading) return;                       // no double runs
  safeEmit(state.copyWith(status: ViewStatus.loading, failure: null));
  final result = await _getOrders(const NoParams());
  switch (result) {
    case Ok(:final value):
      safeEmit(state.copyWith(status: ViewStatus.success, items: value));
    case Err(:final failure):
      safeEmit(state.copyWith(status: ViewStatus.failure, failure: failure));
  }
}
```
- Verbs for actions (`load`, `submit`, `delete`, `toggleFavorite`); they
  return `Future<void>` so callers (`RefreshIndicator`) can await them.
- Cubits always `safeEmit`, never `emit` [check]: the screen may close
  mid-await. Bloc handlers emit through their `Emitter`, which is safe,
  with one catch: a handler cancelled by `restartable` drops its emits
  while the work it started (a request, a `PaginationController`) goes on.
  When the next handler decides there is nothing to do, check that the
  cancelled work did not leave the state half-way (`ProductsSearchBloc`
  restarts a search still loading).
- Depend on use cases through private named constructor parameters:
  `OrdersCubit({required this._getOrders})`. Never on repositories, Dio or
  stores (`AppSettingsCubit` is the one exception).
- Pure Dart [check]: no widgets, `BuildContext`, controllers, `GlobalKey`,
  `FocusNode`, navigation or `AppLocalizations`. Navigation and messages
  are the listener's job; text is resolved in widgets.
- `CancelledFailure` is never shown: an operation the user or a newer
  request cancelled ends quietly.
- No derived data in state when a getter on the state can compute it.

## Paginated lists: `PaginationController`

Never hand-roll paging. The state holds a `PaginationState<T>`; a
`PaginationController<T>` (core/pagination/) does the work: first page,
next pages, refresh keeping the list, stale pages after a refresh or a new
query, duplicates, retry, cancel.

```dart
class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit({required GetOrdersUseCase getOrders})
    : _orders = PaginationController(
        pageSize: 20,
        keyOf: (order) => order.id,
        fetchPage: (page) => getOrders(                     // PageRequest:
          GetOrdersParams(offset: page.offset, limit: page.limit), // page, offset,
        ),                                                  // limit, cursor
      ),
      super(const OrdersState());

  final PaginationController<Order> _orders;

  Future<void> load() => _orders.refresh(_emit);           // first page, pull-to-refresh
  Future<void> loadMore() => _orders.loadNextPage(_emit);  // AppInfiniteScroll
  Future<void> retry() => _orders.retry(_emit);            // AppLoadMoreFooter, failure view
  void remove(Order order) =>                              // local edit, no reload
      _orders.update(_emit, (items) => [...items]..remove(order));

  void _emit(PaginationState<Order> orders) =>
      safeEmit(state.copyWith(orders: orders));
}
```
In a Bloc handler pass the handler's emitter:
`(event, emit) => _results.loadNextPage((page) => emit(state.copyWith(results: page)))`;
for a new query call `reset` then `refresh` (see `ProductsSearchBloc`).
Repositories return `PageResult<T>` (`items`, `hasMore`, `total`,
`nextCursor`); the widgets read `PaginationState` (presentation rules).

## Logging

`AppBlocObserver` prints every event and every state change as the fields
that changed (`products.status: loading → success`), in debug builds:
`LOG_BLOC` in env/dev.json is `none`, `changes` or `all` (also creation
and closing). Freezed states print well by default; a hand-written state
needs a `toString` in the same `Name(field: value)` shape.

## Testing

Every cubit and bloc gets a `bloc_test` file mirroring its path under
`test/` (see testing rules): one test per outcome (success, failure,
re-entry). Debounced blocs: `wait:` longer than the debounce.
