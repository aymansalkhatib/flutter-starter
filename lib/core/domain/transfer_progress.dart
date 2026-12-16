/// Receives the progress of an upload or a download.
typedef ProgressListener = void Function(TransferProgress progress);

/// How far an upload or a download is: [sent] of [total] bytes.
///
/// Keep it in the state (`uploadProgress`) and show it with
/// `AppUploadProgress`.
final class TransferProgress {
  const TransferProgress(this.sent, this.total);

  static const TransferProgress none = TransferProgress(0, 0);

  final int sent;

  /// 0 or less when the size is unknown (a streamed response).
  final int total;

  /// From 0 to 1; null when the total is unknown.
  double? get fraction => total > 0 ? (sent / total).clamp(0.0, 1.0) : null;

  /// From 0 to 100; null when the total is unknown.
  int? get percent => switch (fraction) {
    final double value => (value * 100).round(),
    null => null,
  };

  bool get isDone => total > 0 && sent >= total;

  @override
  bool operator ==(Object other) =>
      other is TransferProgress && other.sent == sent && other.total == total;

  @override
  int get hashCode => Object.hash(sent, total);

  @override
  String toString() => 'TransferProgress($sent/$total)';
}
