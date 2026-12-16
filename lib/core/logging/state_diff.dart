import 'dart:math' as math;

/// Describes what changed between two states, field by field, from their
/// `toString()`: freezed prints `Name(field: value, ...)`, so
/// `ProductsState(products: PaginationState(status: ViewStatus.loading))`
/// becoming `...success` reads `products.status: loading → success`.
///
/// Best effort, never wrong: free text inside a value (a product titled
/// "Socks, blue" or "Nice :)") is tolerated, and whatever cannot be split
/// into fields is compared as text, shown around its first difference.
abstract final class StateDiff {
  /// The changed fields as (path, before, after); `path` is empty when the
  /// states are compared whole.
  static List<({String path, String before, String after})> changes(
    Object? previous,
    Object? next,
  ) {
    final changes = <({String path, String before, String after})>[];
    _diff('', _Parser.parse('$previous'), _Parser.parse('$next'), changes);
    return changes;
  }

  /// One plain line per changed field: `status: loading → success`.
  static List<String> describe(Object? previous, Object? next) => [
    for (final change in changes(previous, next))
      change.path.isEmpty
          ? '${change.before} → ${change.after}'
          : '${change.path}: ${change.before} → ${change.after}',
  ];

  static void _diff(
    String path,
    _Node a,
    _Node b,
    List<({String path, String before, String after})> out,
  ) {
    if (a.text == b.text) return;
    if (a is _Object && b is _Object && a.name == b.name) {
      for (final key in {...a.fields.keys, ...b.fields.keys}) {
        _diff(
          path.isEmpty ? key : '$path.$key',
          a.fields[key] ?? const _Scalar('—'),
          b.fields[key] ?? const _Scalar('—'),
          out,
        );
      }
      return;
    }
    if (a is _List && b is _List) {
      final after = a.length == b.length ? '${b.summary} (changed)' : b.summary;
      out.add((path: path, before: a.summary, after: after));
      return;
    }
    if (a.text.length > _Node.maxLength || b.text.length > _Node.maxLength) {
      final (before, after) = _window(a.text, b.text);
      out.add((path: path, before: before, after: after));
      return;
    }
    out.add((path: path, before: a.summary, after: b.summary));
  }

  /// Both texts around their first difference: `…status: loading, it…`.
  static (String, String) _window(String a, String b) {
    var first = 0;
    while (first < a.length && first < b.length && a[first] == b[first]) {
      first++;
    }
    final start = math.max(0, first - 20);
    String cut(String text) {
      final end = math.min(text.length, first + 40);
      if (start >= end) return '…';
      return '${start > 0 ? '…' : ''}${text.substring(start, end)}'
          '${end < text.length ? '…' : ''}';
    }

    return (cut(a), cut(b));
  }
}

sealed class _Node {
  const _Node(this.text);

  final String text;

  /// Short text for a diff line.
  String get summary;

  static const int maxLength = 60;

  static String cut(String text) =>
      text.length <= maxLength ? text : '${text.substring(0, maxLength)}…';
}

final class _Scalar extends _Node {
  const _Scalar(super.text);

  /// `ViewStatus.loading` reads `loading`; an empty string reads `""`.
  @override
  String get summary {
    if (text.isEmpty) return '""';
    final value = RegExp(r'^[A-Z]\w*\.(\w+)$').firstMatch(text)?.group(1);
    return _Node.cut(value ?? text);
  }
}

final class _List extends _Node {
  const _List(super.text, this.length);

  final int length;

  @override
  String get summary => switch (length) {
    0 => '[]',
    1 => '[1 item]',
    _ => '[$length items]',
  };
}

final class _Object extends _Node {
  const _Object(super.text, this.name, this.fields);

  final String name;
  final Map<String, _Node> fields;

  @override
  String get summary => text.length <= _Node.maxLength ? text : '$name(…)';
}

/// Reads the `toString()` of freezed classes and lists.
abstract final class _Parser {
  static final RegExp _objectStart = RegExp(r'^([A-Za-z_$][\w$]*)(<.*?>)?\(');

  /// `name: value`; an empty string prints as `name:` (`query: ` trimmed).
  static final RegExp _field = RegExp(r'^([A-Za-z_$][\w$]*):(?: ([\s\S]*))?$');

  static _Node parse(String text) => _value(text.trim());

  static _Node _value(String text) {
    final start = _objectStart.firstMatch(text);
    if (start != null && text.endsWith(')')) {
      // The outer brackets are freezed's own: trust them instead of
      // matching brackets that free text inside may unbalance.
      final fields = _fields(text.substring(start.end, text.length - 1));
      if (fields != null) return _Object(text, start.group(1)!, fields);
    }
    if (text.startsWith('[') && text.endsWith(']')) {
      // A count is only right when the brackets balance.
      final items = _split(text.substring(1, text.length - 1), strict: true);
      if (items != null) return _List(text, items.length);
    }
    return _Scalar(text);
  }

  /// `a: 1, b: [2, 3]` → {a: 1, b: [2, 3]}. A part that is not
  /// `name: value` continues the previous value (`title: Socks, blue`);
  /// null when the first part is not a field.
  static Map<String, _Node>? _fields(String inner) {
    if (inner.trim().isEmpty) return const {};
    final raw = <String, String>{};
    String? last;
    for (final part in _split(inner, strict: false)!) {
      final match = _field.firstMatch(part);
      final name = match?.group(1);
      if (match != null && name != null && !raw.containsKey(name)) {
        last = name;
        raw[name] = (match.group(2) ?? '').trim();
      } else if (last != null) {
        raw[last] = '${raw[last]}, $part';
      } else {
        return null;
      }
    }
    return {
      for (final MapEntry(:key, :value) in raw.entries) key: _value(value),
    };
  }

  /// Splits on `, ` outside brackets. [strict]: null when brackets do not
  /// balance; otherwise a stray closing bracket is ignored.
  static List<String>? _split(String inner, {required bool strict}) {
    if (inner.trim().isEmpty) return const [];
    final parts = <String>[];
    var depth = 0;
    var start = 0;
    for (var i = 0; i < inner.length; i++) {
      final char = inner[i];
      if ('([{'.contains(char)) depth++;
      if (')]}'.contains(char)) depth--;
      if (depth < 0) {
        if (strict) return null;
        depth = 0;
      }
      if (depth == 0 &&
          char == ',' &&
          i + 1 < inner.length &&
          inner[i + 1] == ' ') {
        parts.add(inner.substring(start, i).trim());
        start = i + 2;
      }
    }
    if (strict && depth != 0) return null;
    parts.add(inner.substring(start).trim());
    return parts;
  }
}
