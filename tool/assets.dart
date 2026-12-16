// Writes lib/core/theme/app_assets.dart from the files under assets/:
// one class per bundled folder (AppImages, AppIcons, AppAnimations) with a
// constant per file, so code never spells an asset path.
//
//   dart tool/assets.dart      (or: make assets; make gen runs it too)
//
// The rules (folders, names, sizes) are in .claude/rules/assets.md;
// `make structure` reports what breaks them.
import 'dart:io';

import 'src/assets.dart';

void main() {
  if (!File('pubspec.yaml').existsSync()) {
    stderr.writeln('Run from the project root (where pubspec.yaml is).');
    exit(2);
  }
  final assets = scanBundled();
  File(generatedPath).writeAsStringSync(generateAppAssets(assets));
  Process.runSync('dart', ['format', generatedPath]);
  final count = assets.values.fold<int>(0, (sum, files) => sum + files.length);
  stdout.writeln('Wrote $generatedPath ($count assets).');
  final issues = checkAssets().where((issue) => issue.rule != 'A05');
  for (final issue in issues) {
    stdout.writeln('${issue.path}  [${issue.rule}] ${issue.message}');
  }
}
