/// Thrown by local data sources when stored data cannot be read or written.
/// `guard` turns it into a `CacheFailure`.
final class CacheException implements Exception {
  const CacheException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'CacheException: $message';
}
