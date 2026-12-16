/// Why an operation failed, as a closed set of types.
///
/// Repositories return these inside `Err`; cubits store them in state; the UI
/// turns them into text with `failure.message(context.l10n)`
/// (core/l10n/failure_message.dart). A failure never carries a raw exception
/// or `toString()` output: causes are logged where they are caught.
sealed class Failure {
  const Failure();

  /// Whether repeating the same operation can succeed (drives retry buttons).
  bool get isRetryable => false;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other.runtimeType == runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;
}

/// No connection, or the host could not be reached.
final class NetworkFailure extends Failure {
  const NetworkFailure();

  @override
  bool get isRetryable => true;
}

/// The server did not answer within the configured timeouts.
final class TimeoutFailure extends Failure {
  const TimeoutFailure();

  @override
  bool get isRetryable => true;
}

/// HTTP 401: wrong credentials, or the session expired.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({this.serverMessage});

  /// Message sent by the server, shown as-is when present.
  final String? serverMessage;

  @override
  bool operator ==(Object other) =>
      other is UnauthorizedFailure && other.serverMessage == serverMessage;

  @override
  int get hashCode => Object.hash(runtimeType, serverMessage);
}

/// The server answered with an error status other than 401.
final class ServerFailure extends Failure {
  const ServerFailure({this.statusCode, this.serverMessage});

  final int? statusCode;

  /// Message sent by the server, shown as-is when present.
  final String? serverMessage;

  @override
  bool get isRetryable => (statusCode ?? 0) >= 500;

  @override
  bool operator ==(Object other) =>
      other is ServerFailure &&
      other.statusCode == statusCode &&
      other.serverMessage == serverMessage;

  @override
  int get hashCode => Object.hash(runtimeType, statusCode, serverMessage);
}

/// A file is larger than the app or the server accepts: checked before an
/// upload (`maxBytes` known), or answered by the server with 413.
final class FileTooLargeFailure extends Failure {
  const FileTooLargeFailure({this.maxBytes});

  /// The limit, when the app knows it.
  final int? maxBytes;

  @override
  bool operator ==(Object other) =>
      other is FileTooLargeFailure && other.maxBytes == maxBytes;

  @override
  int get hashCode => Object.hash(runtimeType, maxBytes);
}

/// Data stored on the device could not be read or written.
final class CacheFailure extends Failure {
  const CacheFailure();
}

/// The request was cancelled on purpose, usually because a newer one
/// replaced it. Cubits ignore it; it is never shown to the user.
final class CancelledFailure extends Failure {
  const CancelledFailure();
}

/// Anything else: parsing errors, contract mismatches, bugs.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure();
}
