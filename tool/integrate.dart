// Installs an integration (Google Sign-In, push notifications...) described
// by `.claude/skills/<skill>/integration.json`: adds its packages, copies
// its code templates into the project, wires them into DI and the router,
// adds platform settings and ARB keys, then prints the steps that need a
// person (consoles, keys, store settings).
//
//   dart tool/integrate.dart list
//   dart tool/integrate.dart <id>          (or: make integrate name=<id>)
//
// The matching skill (`/add-<id>`) explains the integration and how to use
// it. Nothing is overwritten: the install stops if a target file exists.
import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  if (!File('pubspec.yaml').existsSync()) _fail('Run from the project root.');
  final integrations = _Integration.all();
  if (args.isEmpty || args.first == 'list') {
    stdout.writeln('Integrations (make integrate name=<id>):');
    for (final integration in integrations) {
      stdout.writeln('  ${integration.id.padRight(20)} ${integration.title}');
    }
    return;
  }
  final integration = integrations
      .where((candidate) => candidate.id == args.first)
      .firstOrNull;
  if (integration == null) _fail('Unknown integration "${args.first}".');
  try {
    integration.install();
  } on _IntegrateError catch (error) {
    _fail(error.message);
  }
}

Never _fail(String message) {
  stderr.writeln(message);
  exit(64);
}

final class _IntegrateError implements Exception {
  _IntegrateError(this.message);

  final String message;
}

final String _package = RegExp(
  r'^name:\s*(\S+)',
  multiLine: true,
).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1)!;

final class _Integration {
  _Integration(this.directory, this.manifest);

  final Directory directory;
  final Map<String, dynamic> manifest;

  String get id => manifest['id'] as String;
  String get title => manifest['title'] as String;

  static List<_Integration> all() => [
    for (final dir in Directory('.claude/skills').listSync())
      if (dir is Directory && File('${dir.path}/integration.json').existsSync())
        _Integration(
          dir,
          jsonDecode(File('${dir.path}/integration.json').readAsStringSync())
              as Map<String, dynamic>,
        ),
  ]..sort((a, b) => a.id.compareTo(b.id));

  List<String> _strings(String key, [Map<String, dynamic>? from]) =>
      ((from ?? manifest)[key] as List<dynamic>? ?? const []).cast<String>();

  Map<String, dynamic> _map(String key, [Map<String, dynamic>? from]) =>
      (from ?? manifest)[key] as Map<String, dynamic>? ?? const {};

  void install() {
    final files = _map('files').cast<String, String>();
    for (final target in files.values) {
      if (File(target).existsSync()) {
        throw _IntegrateError('$target already exists: "$id" looks installed.');
      }
    }
    _validateEdits();
    final changed = <String>[];
    stdout.writeln('Installing $title...');
    _addPackages();
    for (final MapEntry(key: template, value: target) in files.entries) {
      final source = File('${directory.path}/$template');
      if (!source.existsSync()) {
        throw _IntegrateError('Template missing: ${source.path}');
      }
      File(target)
        ..createSync(recursive: true)
        ..writeAsStringSync(_render(source.readAsStringSync()));
      changed.add(target);
    }
    changed
      ..addAll(_applyEdits())
      ..addAll(_env())
      ..addAll(_wireInjection())
      ..addAll(_wireRoutes())
      ..addAll(_android())
      ..addAll(_ios())
      ..addAll(_arb());
    final dartFiles = changed.where((path) => path.endsWith('.dart')).toList();
    if (dartFiles.isNotEmpty) {
      Process.runSync('dart', ['format', ...dartFiles]);
    }
    stdout
      ..writeln()
      ..writeln('Changed ${changed.toSet().length} files:')
      ..writeAll(changed.toSet().map((path) => '  $path\n'))
      ..writeln()
      ..writeln('Next:')
      ..writeln('  1. make gen && make check')
      ..writeln('  2. Steps that need you (details: /add-$id):');
    for (final step in _strings('manualSteps')) {
      stdout.writeln('     - $step');
    }
  }

  List<Map<String, dynamic>> get _edits =>
      ((manifest['edits'] as List<dynamic>?) ?? const [])
          .cast<Map<String, dynamic>>();

  /// Every edit target must be found before anything changes, so a project
  /// that drifted from the starter gets a clear message, not half an
  /// install.
  void _validateEdits() {
    for (final edit in _edits) {
      final path = edit['file'] as String;
      final file = File(path);
      if (!file.existsSync()) throw _IntegrateError('$path not found.');
      final source = file.readAsStringSync();
      for (final replace in _replacements(edit)) {
        if (!source.contains(replace.from)) {
          throw _IntegrateError(
            '$path no longer contains:\n${replace.from}\n'
            'Apply this step by hand (see /add-$id), nothing was changed.',
          );
        }
      }
    }
  }

  List<({String from, String to})> _replacements(Map<String, dynamic> edit) => [
    for (final item in (edit['replace'] as List<dynamic>? ?? const []))
      (
        from: (item as Map<String, dynamic>)['from'] as String,
        to: _render(item['to'] as String),
      ),
  ];

  List<String> _applyEdits() {
    final changed = <String>[];
    for (final edit in _edits) {
      final path = edit['file'] as String;
      var source = File(path).readAsStringSync();
      for (final replace in _replacements(edit)) {
        source = source.replaceFirst(replace.from, replace.to);
      }
      final lines = _strings('beforeLastBrace', edit);
      if (lines.isNotEmpty) {
        final end = source.lastIndexOf('}');
        final block = lines.map((line) => '${_render(line)}\n').join();
        source =
            '${source.substring(0, end).trimRight()}\n\n$block${source.substring(end)}';
      }
      for (final import in _strings('imports', edit)) {
        source = _addImport(source, _render(import));
      }
      File(path).writeAsStringSync(source);
      changed.add(path);
    }
    return changed;
  }

  /// Adds build-time keys (empty values) to every env/*.json that lacks them.
  List<String> _env() {
    final keys = _map('env');
    if (keys.isEmpty) return const [];
    final changed = <String>[];
    for (final file in Directory('env').listSync()) {
      if (file is! File || !file.path.endsWith('.json')) continue;
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      var added = false;
      for (final MapEntry(:key, :value) in keys.entries) {
        if (json.containsKey(key)) continue;
        json[key] = value;
        added = true;
      }
      if (!added) continue;
      file.writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(json)}\n',
      );
      changed.add(file.path);
    }
    return changed;
  }

  void _addPackages() {
    final packages = [
      ..._strings('packages'),
      for (final dev in _strings('devPackages')) 'dev:$dev',
    ];
    if (packages.isEmpty) return;
    final result = Process.runSync('flutter', [
      '--no-version-check',
      'pub',
      'add',
      ...packages,
    ]);
    if (result.exitCode != 0) {
      throw _IntegrateError('pub add failed:\n${result.stderr}');
    }
  }

  String _render(String template) => _sortImports(
    template.replaceAll('{{package}}', _package),
  );

  List<String> _wireInjection() {
    final injection = _map('injection');
    if (injection.isEmpty) return const [];
    const path = 'lib/app/di/injection.dart';
    const anchor = '  // scaffold:feature-registrations';
    var source = File(path).readAsStringSync();
    if (!source.contains(anchor)) throw _IntegrateError('No anchor in $path');
    final lines = _strings('lines', injection).map((line) => '  $line\n');
    source = source.replaceFirst(anchor, '${lines.join()}$anchor');
    for (final import in _strings('imports', injection)) {
      source = _addImport(source, _render(import));
    }
    File(path).writeAsStringSync(source);
    return const [path];
  }

  List<String> _wireRoutes() {
    final routes = _map('routes');
    if (routes.isEmpty) return const [];
    const routesPath = 'lib/app/router/app_routes.dart';
    const routerPath = 'lib/app/router/app_router.dart';
    final snippet = File(
      '${directory.path}/${routes['append'] as String}',
    ).readAsStringSync();
    var source = File(routesPath).readAsStringSync().trimRight();
    source = '$source\n\n${snippet.replaceAll('{{package}}', _package)}';
    for (final import in _strings('imports', routes)) {
      source = _addImport(source, _render(import));
    }
    File(routesPath).writeAsStringSync(source);
    var router = File(routerPath).readAsStringSync();
    var routerChanged = false;
    for (final (key, anchor) in [
      ('publicPaths', '  // integrate:public-routes'),
      ('guestPaths', '  // integrate:guest-routes'),
    ]) {
      final paths = _strings(key, routes);
      if (paths.isEmpty) continue;
      if (!router.contains(anchor)) {
        throw _IntegrateError('No "$anchor" anchor in $routerPath');
      }
      final entries = paths.map((path) => "  '$path',\n").join();
      router = router.replaceFirst(anchor, '$entries$anchor');
      routerChanged = true;
    }
    if (!routerChanged) return const [routesPath];
    File(routerPath).writeAsStringSync(router);
    return const [routesPath, routerPath];
  }

  List<String> _android() {
    final android = _map('android');
    if (android.isEmpty) return const [];
    final changed = <String>[];
    const manifestPath = 'android/app/src/main/AndroidManifest.xml';
    var manifestXml = File(manifestPath).readAsStringSync();
    for (final permission in _strings('permissions', android)) {
      final line = '<uses-permission android:name="$permission"/>';
      if (manifestXml.contains('"$permission"')) continue;
      manifestXml = manifestXml.replaceFirst(
        '    <application',
        '    $line\n\n    <application',
      );
    }
    for (final entry in _strings('applicationEntries', android)) {
      if (manifestXml.contains(entry.trim())) continue;
      manifestXml = manifestXml.replaceFirst(
        '    </application>',
        '        ${_render(entry)}\n    </application>',
      );
    }
    File(manifestPath).writeAsStringSync(manifestXml);
    changed.add(manifestPath);
    final minCompileSdk = android['minCompileSdk'] as int?;
    if (minCompileSdk != null) {
      const gradlePath = 'android/app/build.gradle.kts';
      final gradle = File(gradlePath).readAsStringSync();
      const current = 'compileSdk = flutter.compileSdkVersion';
      if (gradle.contains(current)) {
        File(gradlePath).writeAsStringSync(
          gradle.replaceFirst(
            current,
            'compileSdk = maxOf(flutter.compileSdkVersion, $minCompileSdk)',
          ),
        );
        changed.add(gradlePath);
      }
    }
    if (android['desugaring'] == true) {
      const gradlePath = 'android/app/build.gradle.kts';
      var gradle = File(gradlePath).readAsStringSync();
      if (!gradle.contains('isCoreLibraryDesugaringEnabled')) {
        gradle = gradle.replaceFirst(
          'compileOptions {',
          'compileOptions {\n        // Java 8+ APIs on older Android, needed by some plugins.\n'
              '        isCoreLibraryDesugaringEnabled = true',
        );
        gradle =
            '${gradle.trimRight()}\n\ndependencies {\n'
            '    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")\n'
            '}\n';
        File(gradlePath).writeAsStringSync(gradle);
        changed.add(gradlePath);
      }
    }
    return changed;
  }

  List<String> _ios() {
    final plist = _map('iosPlist');
    if (plist.isEmpty) return const [];
    const path = 'ios/Runner/Info.plist';
    var source = File(path).readAsStringSync();
    for (final MapEntry(:key, :value) in plist.entries) {
      if (source.contains('<key>$key</key>')) continue;
      final rendered = switch (value) {
        final bool flag => '\t<${flag ? 'true' : 'false'}/>',
        final List<dynamic> items =>
          '\t<array>\n${items.map((item) => '\t\t<string>$item</string>\n').join()}\t</array>',
        _ => '\t<string>$value</string>',
      };
      final end = source.lastIndexOf('</dict>');
      source =
          '${source.substring(0, end)}\t<key>$key</key>\n$rendered\n'
          '${source.substring(end)}';
    }
    File(path).writeAsStringSync(source);
    return const [path];
  }

  List<String> _arb() {
    final arb = _map('arb');
    if (arb.isEmpty) return const [];
    final changed = <String>[];
    for (final MapEntry(key: language, value: entries) in arb.entries) {
      final path = 'lib/core/l10n/arb/app_$language.arb';
      final json =
          jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
      json.addAll(entries as Map<String, dynamic>);
      File(
        path,
      ).writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(json)}\n',
      );
      changed.add(path);
    }
    return changed;
  }
}

/// Inserts `import '[uri]';` into the block of package imports, sorted.
String _addImport(String source, String uri) {
  final line = "import '$uri';";
  if (source.contains(line)) return source;
  final lines = source.split('\n');
  final first = lines.indexWhere((l) => l.startsWith("import 'package:"));
  if (first < 0) return '$line\n$source';
  lines.insert(first, line);
  return _sortImports(lines.join('\n'));
}

/// Sorts the block of package imports (directives_ordering). An import may
/// span lines (`import '...'\n    show A, B;`): it moves as one statement.
String _sortImports(String source) {
  final lines = source.split('\n');
  final first = lines.indexWhere((l) => l.startsWith("import 'package:"));
  if (first < 0) return source;
  final statements = <List<String>>[];
  var end = first;
  while (end < lines.length && lines[end].startsWith("import 'package:")) {
    final statement = [lines[end]];
    while (!statement.last.trimRight().endsWith(';') &&
        end + statement.length < lines.length) {
      statement.add(lines[end + statement.length]);
    }
    statements.add(statement);
    end += statement.length;
  }
  final sorted = [...statements]..sort((a, b) => a.first.compareTo(b.first));
  lines.replaceRange(first, end, [for (final s in sorted) ...s]);
  return lines.join('\n');
}
