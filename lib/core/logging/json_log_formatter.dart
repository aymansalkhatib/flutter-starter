import 'dart:convert';

import 'package:flutter_starter/core/logging/log_masking.dart';
import 'package:flutter_starter/core/logging/log_style.dart';

/// Pretty-prints a decoded JSON value for the console: two-space indent,
/// colored keys, strings, numbers and literals, sensitive values masked
/// ([LogMasking]), and limits so one large response never floods the log.
final class JsonLogFormatter {
  const JsonLogFormatter({
    this.maxDepth = 8,
    this.maxListItems = 8,
    this.maxStringLength = 300,
    this.maxLines = 200,
  });

  /// Deeper objects print as `{…}` and `[…]`.
  final int maxDepth;

  /// Longer lists print their first items and `… N more items`.
  final int maxListItems;

  /// Longer strings are cut and end with `…`.
  final int maxStringLength;

  /// Longer output stops with `… N more lines`.
  final int maxLines;

  /// [value] as lines, without a trailing newline. [inRequest] decides
  /// whether a `code` field is masked (see [LogMasking.isSensitive]).
  List<String> format(Object? value, {bool inRequest = false}) {
    final lines = <String>[];
    _write(lines, '', '', value, comma: false, depth: 0, inRequest: inRequest);
    if (lines.length <= maxLines) return lines;
    return [
      ...lines.take(maxLines),
      LogStyle.grey('… ${lines.length - maxLines} more lines'),
    ];
  }

  void _write(
    List<String> lines,
    String indent,
    String lead,
    Object? value, {
    required bool comma,
    required int depth,
    required bool inRequest,
  }) {
    final end = comma ? _punctuation(',') : '';
    switch (value) {
      case final Map<dynamic, dynamic> map:
        if (map.isEmpty || depth >= maxDepth) {
          final text = map.isEmpty ? '{}' : '{…}';
          lines.add('$indent$lead${_punctuation(text)}$end');
          return;
        }
        lines.add('$indent$lead${_punctuation('{')}');
        final entries = map.entries.toList();
        for (var i = 0; i < entries.length; i++) {
          final key = '${entries[i].key}';
          final keyLead =
              '${LogStyle.cyan(jsonEncode(key))}${_punctuation(':')} ';
          final more = i < entries.length - 1;
          if (LogMasking.isSensitive(key, inRequest: inRequest)) {
            lines.add(
              '$indent  $keyLead${LogStyle.grey('"${LogMasking.mask}"')}'
              '${more ? _punctuation(',') : ''}',
            );
          } else {
            _write(
              lines,
              '$indent  ',
              keyLead,
              entries[i].value,
              comma: more,
              depth: depth + 1,
              inRequest: inRequest,
            );
          }
        }
        lines.add('$indent${_punctuation('}')}$end');
      case final List<dynamic> list:
        if (list.isEmpty || depth >= maxDepth) {
          final text = list.isEmpty ? '[]' : '[…]';
          lines.add('$indent$lead${_punctuation(text)}$end');
          return;
        }
        lines.add('$indent$lead${_punctuation('[')}');
        final shown = list.length > maxListItems ? maxListItems : list.length;
        for (var i = 0; i < shown; i++) {
          _write(
            lines,
            '$indent  ',
            '',
            list[i],
            comma: i < list.length - 1,
            depth: depth + 1,
            inRequest: inRequest,
          );
        }
        if (list.length > shown) {
          lines.add(
            '$indent  ${LogStyle.grey('… ${list.length - shown} more items')}',
          );
        }
        lines.add('$indent${_punctuation(']')}$end');
      case final String text:
        lines.add('$indent$lead${LogStyle.green(_string(text))}$end');
      case num() || bool() || null:
        final literal = '$value';
        final colored = value is num
            ? LogStyle.magenta(literal)
            : LogStyle.yellow(literal);
        lines.add('$indent$lead$colored$end');
      default:
        lines.add('$indent$lead${LogStyle.green(_string('$value'))}$end');
    }
  }

  String _string(String text) => text.length <= maxStringLength
      ? jsonEncode(text)
      : '${jsonEncode(text.substring(0, maxStringLength))}…';

  static String _punctuation(String text) => LogStyle.grey(text);
}
