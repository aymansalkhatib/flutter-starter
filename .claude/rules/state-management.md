---
paths:
  - "lib/**/cubit/**"
  - "lib/core/bloc/**"
  - "lib/core/pagination/**"
  - "lib/core/settings/**"
---
# State management (Cubit)

## Cubits only

Every screen uses a **Cubit**: methods in, states out. No Blocs: a `bloc/`
folder fails `make structure` [check]. What a Bloc's event transformers
would add, a cubit does in a line or two:

| The screen needs... | In the cubit | Example |
|---|---|---|
| wait for a pause, then only the latest input | a `Debouncer` (core/utils), cancelled in `close()` | search as you type (`ProductsSearchCubit`) |
| the latest request wins | a new query calls `reset` on the `PaginationController` (late pages are dropped); a `CancelSignal` stops the old request | search, switching filters or tabs quickly |
| ignore repeats while one runs | `if (state.status.isLoading) return;` (the `PaginationController` does it for pages) | "load more", a pay button |
| one at a time, in order | chain on the previous call: `_writes = _writes.then((_) => _save(item))` | a cart or a queue of writes |
| a stream of outside events (socket, location) | a `StreamSubscription`, cancelled in `close()` | live prices, chat |

## Shape

- One cubit per screen [check]:
  `presentation/<screen>/cubit/<screen>_cubit.dart` + `<screen>_state.dart`.
  Registered with `registerFactory` (or `registerFactoryParam` when it needs
  an argument) [check], provided by the screen's `BlocProvider`, closed with
  it.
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
  mid-await.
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
For a new query call `reset` then `refresh` (see `ProductsSearchCubit`).
Repositories return `PageResult<T>` (`items`, `hasMore`, `total`,
`nextCursor`); the widgets read `PaginationState` (presentation rules).

## Logging

`AppBlocObserver` prints every state change as the fields that changed
(`products.status: loading → success`), in debug builds: `LOG_BLOC` in
env/dev.json is `none`, `changes` or `all` (also creation and closing).
Freezed states print well by default; a hand-written state needs a
`toString` in the same `Name(field: value)` shape.

## Testing

Every cubit gets a `bloc_test` file mirroring its path under `test/` (see
testing rules): one test per outcome (success, failure, re-entry).
Debounced cubits: `wait:` longer than the debounce.
