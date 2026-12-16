import 'package:flutter_starter/core/domain/cancel_signal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('notifies each listener once', () {
    final signal = CancelSignal();
    var calls = 0;
    signal
      ..onCancel(() => calls++)
      ..cancel()
      ..cancel();

    expect(signal.isCancelled, isTrue);
    expect(calls, 1);
  });

  test('runs a listener added after cancelling right away', () {
    final signal = CancelSignal()..cancel();
    var called = false;

    signal.onCancel(() => called = true);

    expect(called, isTrue);
  });

  test('a removed listener is not called', () {
    final signal = CancelSignal();
    var called = false;
    final remove = signal.onCancel(() => called = true);

    remove();
    signal.cancel();

    expect(called, isFalse);
  });
}
