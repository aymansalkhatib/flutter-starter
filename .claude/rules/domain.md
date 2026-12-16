---
paths:
  - "lib/features/**/domain/**"
  - "lib/core/domain/**"
---
# Domain layer

Pure Dart [check]: no Flutter, Dio, Hive, bloc, `dart:io` or `dart:ui`.
It is the stable core: data and presentation depend on it, never the reverse.

## Entities (`domain/entities/<entity>.dart`)

- Freezed, immutable, **no JSON** and **no suffix** (`Product`, not
  `ProductEntity`) [check].
- Shaped for the app, not the API: friendly names (`imageUrl`), flattened
  where useful (`rating`, `reviewCount`), typed (`DateTime`, enums).

## Repository interfaces (`domain/repositories/<feature>_repository.dart`)

```dart
abstract interface class OrdersRepository {
  Future<Result<List<Order>>> getOrders();
  Future<Result<Order>> getOrder(int id);
  Future<Result<void>> cancelOrder(int id);
}
```
Return `Future<Result<T>>`; never throw; document fallback behavior.

## Use cases (`domain/usecases/<verb>_<noun>_use_case.dart`)

```dart
final class CancelOrderParams {
  const CancelOrderParams({required this.id, required this.reason});
  final int id;
  final String reason;
}

class CancelOrderUseCase implements UseCase<void, CancelOrderParams> {
  const CancelOrderUseCase(this._repository);
  final OrdersRepository _repository;

  @override
  Future<Result<void>> call(CancelOrderParams params) =>
      _repository.cancelOrder(params.id);
}
```
- One operation per use case, always present even when it only delegates:
  it is the seam for business rules (trimming input, combining
  repositories, permission checks) and for tests.
- Params class in the same file, `final class <Name>Params`; no params →
  `NoParams`.

## Failures (`core/domain/failure.dart`)

A sealed set: `NetworkFailure`, `TimeoutFailure`, `UnauthorizedFailure`,
`ServerFailure`, `CacheFailure`, `UnexpectedFailure`. Add a subtype only for
a new outcome the user must see differently, then handle it in
`failure_message.dart` (the switch is exhaustive, so the compiler points
there).
