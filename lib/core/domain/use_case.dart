import 'package:flutter_starter/core/domain/result.dart';

/// One business operation. A use case holds the repositories it needs and
/// exposes a single [call], so a cubit invokes it like a function:
/// `await _getProducts(const NoParams())`.
///
/// Rules: one operation per class; params are a plain class in the same file
/// (`<Name>Params`); the return type is always `Future<Result<T>>`.
abstract interface class UseCase<T, P> {
  Future<Result<T>> call(P params);
}

/// Params for use cases that need no input.
final class NoParams {
  const NoParams();
}
