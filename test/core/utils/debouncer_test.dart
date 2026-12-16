import 'package:flutter_starter/core/utils/debouncer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const duration = Duration(milliseconds: 20);
  const longer = Duration(milliseconds: 60);

  test('runs only the last action, once the calls pause', () async {
    final debouncer = Debouncer(duration);
    final ran = <String>[];

    debouncer
      ..call(() => ran.add('p'))
      ..call(() => ran.add('ph'))
      ..call(() => ran.add('pho'));
    expect(ran, isEmpty);
    await Future<void>.delayed(longer);

    expect(ran, ['pho']);
  });

  test('runs again after the next pause', () async {
    final debouncer = Debouncer(duration);
    final ran = <String>[];

    debouncer(() => ran.add('ph'));
    await Future<void>.delayed(longer);
    debouncer(() => ran.add('phone'));
    await Future<void>.delayed(longer);

    expect(ran, ['ph', 'phone']);
  });

  test('cancel drops the waiting action', () async {
    final debouncer = Debouncer(duration);
    var ran = false;

    debouncer(() => ran = true);
    debouncer.cancel();
    await Future<void>.delayed(longer);

    expect(ran, isFalse);
  });
}
