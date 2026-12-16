import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter_starter/core/logging/log_style.dart';

/// Receives every log line (or multi-line block).
typedef LogOutput = void Function(String text);

/// The only logging entry point: `print` is never used.
///
/// Debug builds print colored lines to the console (the IDE's debug
/// console, the `flutter run` terminal and logcat):
///
/// ```
/// 12:03:22.120 HTTP  ┌─ → GET #3 https://dummyjson.com/auth/products
/// 12:03:22.540 BLOC  ◆ ProductsCubit  products.status: loading → success
/// 12:03:23.010 ROUTE → /products/3
/// 12:03:24.300 INFO  [Auth] Signed in
/// ```
///
/// Release builds print nothing; [error] still reaches `developer.log`,
/// the place to forward to crash reporting (Crashlytics, Sentry) once added.
/// Never log tokens, passwords or personal data: the network and bloc
/// loggers mask what they print, messages written here are yours to check.
abstract final class AppLogger {
  /// Where debug lines go. Tests replace it to read what was logged.
  static LogOutput output = _console;

  /// Debug builds log; release and profile builds stay silent.
  static bool get enabled => kDebugMode;

  static void debug(String message, {String tag = 'App'}) =>
      _log(LogStyle.grey('DEBUG'), '${LogStyle.grey('[$tag]')} $message');

  static void info(String message, {String tag = 'App'}) =>
      _log(LogStyle.blue('INFO'), '${LogStyle.grey('[$tag]')} $message');

  static void warning(String message, {String tag = 'App'}) => _log(
    LogStyle.yellow('WARN'),
    '${LogStyle.grey('[$tag]')} ${LogStyle.yellow(message)}',
  );

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String tag = 'App',
  }) {
    if (!enabled) {
      developer.log(
        message,
        name: tag,
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }
    _log(
      LogStyle.bold(LogStyle.red('ERROR')),
      '${LogStyle.grey('[$tag]')} ${LogStyle.red(message)}',
      details: [
        if (error != null) LogStyle.red('$error'),
        if (stackTrace != null) ...frames(stackTrace).map(LogStyle.grey),
      ],
    );
  }

  /// A line from one of the app's loggers: [channel] is HTTP, BLOC or
  /// ROUTE; [details] continue under it, aligned after the time.
  static void trace(
    String channel,
    String message, {
    List<String> details = const [],
  }) => _log(channel, message, details: details);

  /// The first [count] frames of [stackTrace]: enough to find the call.
  static List<String> frames(StackTrace stackTrace, {int count = 8}) =>
      '$stackTrace'
          .split('\n')
          .where((line) => line.trim().isNotEmpty)
          .take(count)
          .toList();

  /// Time (12 characters), a space, the channel (5) and a space.
  static final String _indent = ' ' * 19;

  static void _log(
    String channel,
    String message, {
    List<String> details = const [],
  }) {
    if (!enabled) return;
    final head = '${LogStyle.grey(_time())} ${_pad(channel)} $message';
    output([head, for (final line in details) '$_indent$line'].join('\n'));
  }

  /// Channels take 5 characters (`INFO `, `HTTP `), colors aside.
  static String _pad(String channel) {
    final visible = channel.replaceAll(_ansi, '').length;
    return visible >= 5 ? channel : '$channel${' ' * (5 - visible)}';
  }

  static final RegExp _ansi = RegExp('\x1B\\[[0-9;]*m');

  static String _time() {
    final now = DateTime.now();
    String two(int value) => '$value'.padLeft(2, '0');
    return '${two(now.hour)}:${two(now.minute)}:${two(now.second)}.'
        '${'${now.millisecond}'.padLeft(3, '0')}';
  }

  static void _console(String text) => debugPrint(text);
}
