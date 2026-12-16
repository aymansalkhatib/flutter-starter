import 'package:flutter_starter/core/config/env.dart';

/// ANSI colors for the debug console.
///
/// The VS Code debug console, Android Studio's Run window and the
/// `flutter run` terminal render them. Where escape codes show up as text
/// (logcat, Xcode), run with `LOG_COLORS=false` in env/dev.json.
abstract final class LogStyle {
  /// From `LOG_COLORS`; tests turn it off to compare plain text.
  static bool enabled = Env.logColors;

  static String bold(String text) => _wrap('1', text);
  static String grey(String text) => _wrap('90', text);
  static String red(String text) => _wrap('91', text);
  static String green(String text) => _wrap('92', text);
  static String yellow(String text) => _wrap('93', text);
  static String blue(String text) => _wrap('94', text);
  static String magenta(String text) => _wrap('95', text);
  static String cyan(String text) => _wrap('96', text);

  /// White on red: server errors (5xx).
  static String alert(String text) => _wrap('97;41', text);

  static String _wrap(String code, String text) =>
      enabled && text.isNotEmpty ? '\x1B[${code}m$text\x1B[0m' : text;
}
