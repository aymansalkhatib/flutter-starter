import 'dart:io';

import 'package:flutter_starter/core/theme/app_assets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every AppAssets path exists and is bundled', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final path in AppAssets.all) {
      expect(File(path).existsSync(), isTrue, reason: path);
      final folder = path.substring(0, path.lastIndexOf('/') + 1);
      expect(pubspec, contains('- $folder'), reason: '$folder in pubspec');
    }
  });
}
