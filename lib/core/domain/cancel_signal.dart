/// Lets a caller stop an operation it started: an upload the user
/// abandons, a search that a newer query replaces.
///
/// Pure Dart, so it travels from a cubit through a use case and a
/// repository to `ApiClient`, which cancels the HTTP request; the
/// operation then ends with `Err(CancelledFailure())`, which screens
/// ignore.
///
/// ```dart
/// _upload = CancelSignal();
/// await _uploadImage(UploadImageParams(file: file, cancel: _upload));
/// ...
/// void cancelUpload() => _upload?.cancel();
/// ```
final class CancelSignal {
  bool _cancelled = false;
  final List<void Function()> _listeners = [];

  bool get isCancelled => _cancelled;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    final listeners = [..._listeners];
    _listeners.clear();
    for (final listener in listeners) {
      listener();
    }
  }

  /// Runs [listener] when [cancel] is called, or now if it already was.
  /// Returns a function that removes it: call it once the operation ends,
  /// so a signal reused for many requests keeps no listener for long.
  void Function() onCancel(void Function() listener) {
    if (_cancelled) {
      listener();
      return () {};
    }
    _listeners.add(listener);
    return () => _listeners.remove(listener);
  }
}
