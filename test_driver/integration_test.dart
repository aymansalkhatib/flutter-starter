import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

/// Host side of `make e2e`: writes the screenshots the test sends back.
Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    final screenshots = data?['screenshots'] as Map<String, dynamic>? ?? {};
    for (final MapEntry(key: name, value: png) in screenshots.entries) {
      final file = File('build/screenshots/$name.png');
      await file.create(recursive: true);
      await file.writeAsBytes(base64Decode(png as String));
    }
  },
);
