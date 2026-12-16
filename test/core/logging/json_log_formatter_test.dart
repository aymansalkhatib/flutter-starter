import 'package:flutter_starter/core/logging/json_log_formatter.dart';
import 'package:flutter_starter/core/logging/log_style.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => LogStyle.enabled = false);
  tearDown(() => LogStyle.enabled = true);

  const formatter = JsonLogFormatter(
    maxDepth: 3,
    maxListItems: 2,
    maxStringLength: 10,
  );

  test('pretty-prints with two-space indentation', () {
    final lines = formatter.format({
      'id': 1,
      'tags': ['a'],
      'active': true,
      'note': null,
    });

    expect(lines, [
      '{',
      '  "id": 1,',
      '  "tags": [',
      '    "a"',
      '  ],',
      '  "active": true,',
      '  "note": null',
      '}',
    ]);
  });

  test('masks secrets at any depth, keeps other values', () {
    final text = formatter
        .format({
          'username': 'emily',
          'auth': {'accessToken': 'abc', 'password': 'p'},
        })
        .join('\n');

    expect(text, contains('"username": "emily"'));
    expect(text, contains('"accessToken": "••••••"'));
    expect(text, contains('"password": "••••••"'));
    expect(text, isNot(contains('abc')));
  });

  test('masks a code in a request, keeps it in a response', () {
    final request = formatter.format({'code': '123456'}, inRequest: true);
    final response = formatter.format({'code': 'E_LIMIT'});

    expect(request.join(), contains('••••••'));
    expect(response.join(), contains('E_LIMIT'));
  });

  test('cuts long strings, long lists and deep nesting', () {
    final text = formatter
        .format({
          'text': 'x' * 50,
          'items': [1, 2, 3, 4, 5],
          'deep': {
            'a': {
              'b': {'c': 1},
            },
          },
        })
        .join('\n');

    expect(text, contains('"${'x' * 10}"…'));
    expect(text, contains('… 3 more items'));
    expect(text, contains('"b": {…}'));
  });

  test('stops after maxLines', () {
    const short = JsonLogFormatter(maxLines: 3);

    final lines = short.format(List.generate(5, (i) => i));

    expect(lines, hasLength(4));
    expect(lines.last, '… 4 more lines');
  });

  test('colors keys and values when colors are on', () {
    LogStyle.enabled = true;

    final line = formatter.format({'id': 1})[1];

    expect(line, contains('\x1B[96m"id"'));
    expect(line, contains('\x1B[95m1'));
  });
}
