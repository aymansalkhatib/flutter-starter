import 'dart:async';

import 'package:flutter_starter/core/logging/app_logger.dart';

/// Runs before every test file: logs stay out of the test output. A test
/// that checks what was logged uses `captureLogs()` (helpers/).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  AppLogger.output = (_) {};
  await testMain();
}
