import 'package:flutter_starter/core/logging/app_logger.dart';
import 'package:flutter_starter/core/logging/log_style.dart';
import 'package:flutter_test/flutter_test.dart';

/// Captures what [AppLogger] prints, without colors, for the current test:
///
/// ```dart
/// final logs = captureLogs();
/// ...
/// expect(logs.text, contains('→ GET #1'));
/// ```
CapturedLogs captureLogs() {
  final logs = CapturedLogs._();
  final output = AppLogger.output;
  final colors = LogStyle.enabled;
  AppLogger.output = logs._entries.add;
  LogStyle.enabled = false;
  addTearDown(() {
    AppLogger.output = output;
    LogStyle.enabled = colors;
  });
  return logs;
}

final class CapturedLogs {
  CapturedLogs._();

  final List<String> _entries = [];

  /// Each call to the output: a line, or a block of lines.
  List<String> get entries => List.unmodifiable(_entries);

  /// Everything logged, as one text.
  String get text => _entries.join('\n');
}
