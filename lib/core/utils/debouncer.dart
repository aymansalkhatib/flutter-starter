import 'dart:async';

/// Runs an action once calls stop coming for [duration]: each call
/// replaces the action still waiting. For search as you type, in the
/// cubit:
///
/// ```dart
/// final _debouncer = Debouncer(const Duration(milliseconds: 350));
///
/// void search(String text) => _debouncer(() => _runSearch(text));
///
/// @override
/// Future<void> close() {
///   _debouncer.cancel();
///   return super.close();
/// }
/// ```
final class Debouncer {
  Debouncer(this.duration);

  final Duration duration;

  Timer? _timer;

  void call(void Function() action) {
    _timer?.cancel();
    _timer = Timer(duration, action);
  }

  /// Drops the action still waiting, if any. Call it from `close()`, so no
  /// action runs after the cubit is gone.
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}
