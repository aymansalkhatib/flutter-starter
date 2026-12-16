import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';

/// Turns a [Failure] into text for the user. Server-provided messages win;
/// everything else maps to a fixed, translated sentence.
extension FailureMessage on Failure {
  String message(AppLocalizations l10n) => switch (this) {
    NetworkFailure() => l10n.errorNoConnection,
    TimeoutFailure() => l10n.errorTimeout,
    UnauthorizedFailure(:final serverMessage) =>
      serverMessage ?? l10n.errorUnauthorized,
    ServerFailure(:final serverMessage, :final statusCode) =>
      serverMessage ??
          ((statusCode ?? 0) >= 500 ? l10n.errorServer : l10n.errorUnexpected),
    FileTooLargeFailure(:final maxBytes) =>
      maxBytes == null
          ? l10n.errorFileTooLarge
          : l10n.errorFileTooLargeMax(_megabytes(maxBytes)),
    CacheFailure() => l10n.errorCache,
    CancelledFailure() || UnexpectedFailure() => l10n.errorUnexpected,
  };
}

/// `10 MB`, `1.5 MB`.
String _megabytes(int bytes) {
  final value = bytes / (1024 * 1024);
  final text = value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
  return '$text MB';
}
