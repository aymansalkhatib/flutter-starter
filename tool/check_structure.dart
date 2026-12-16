// Checks lib/ against the project's structure rules and exits with code 1
// when any is broken. Run it with `make structure`; `make check` and the
// Claude Code Stop hook run it too.
//
// Every violation prints as `path:line  [ID] message`. The rules are
// explained in CLAUDE.md and .claude/rules/. Add a rule here whenever a
// convention can be checked mechanically: a check beats a reminder.
import 'dart:io';

import 'src/assets.dart';

void main() {
  if (!File('pubspec.yaml').existsSync() || !Directory('lib').existsSync()) {
    stderr.writeln('Run from the project root (where pubspec.yaml is).');
    exit(2);
  }
  final project = _Project.load();
  final violations = [
    ..._checkLayout(project),
    ..._checkFeatureFiles(project),
    ..._checkScreens(project),
    ..._checkWidgets(project),
    ..._checkImports(project),
    ..._checkCode(project),
    ..._checkWiring(project),
    ..._checkAssets(project),
  ]..sort();

  if (violations.isEmpty) {
    stdout.writeln(
      'Structure OK: ${project.files.length} files follow the rules.',
    );
    return;
  }
  violations.forEach(stdout.writeln);
  final files = violations.map((v) => v.path).toSet().length;
  stdout
    ..writeln()
    ..writeln(
      '${violations.length} violation(s) in $files file(s). '
      'Rules: CLAUDE.md and .claude/rules/.',
    );
  exitCode = 1;
}

// ---------------------------------------------------------------------------
// Model

final class _Violation implements Comparable<_Violation> {
  _Violation(this.path, this.line, this.rule, this.message);

  final String path;
  final int line;
  final String rule;
  final String message;

  @override
  int compareTo(_Violation other) {
    final byPath = path.compareTo(other.path);
    return byPath != 0 ? byPath : line.compareTo(other.line);
  }

  @override
  String toString() => '${line > 0 ? '$path:$line' : path}  [$rule] $message';
}

final class _SourceFile {
  _SourceFile(this.path, this.content) : lines = content.split('\n');

  /// Relative to the project root, with `/` separators: `lib/core/...`.
  final String path;
  final String content;
  final List<String> lines;

  List<String> get segments => path.split('/');
  String get name => segments.last;
  String get stem => name.substring(0, name.length - '.dart'.length);

  bool get isFeature => path.startsWith('lib/features/');
  bool get isCore => path.startsWith('lib/core/');

  /// `products` for `lib/features/products/...`, otherwise null.
  String? get feature => isFeature ? segments[2] : null;

  /// `data`, `domain`, `presentation` or `di` inside a feature.
  String? get layer => isFeature && segments.length > 4 ? segments[3] : null;

  Iterable<String> get imports => lines
      .map(_importPattern.firstMatch)
      .whereType<RegExpMatch>()
      .map((match) => match.group(1)!);

  /// Lines that are not comments, with their 1-based numbers.
  Iterable<(int, String)> get codeLines sync* {
    for (var i = 0; i < lines.length; i++) {
      if (!lines[i].trimLeft().startsWith('//')) yield (i + 1, lines[i]);
    }
  }

  int lineOf(int offset) =>
      '\n'.allMatches(content.substring(0, offset)).length + 1;

  static final RegExp _importPattern = RegExp(r"^import\s+'([^']+)'");
}

final class _Project {
  _Project(this.files, this.arbFiles);

  factory _Project.load() {
    final files = <_SourceFile>[];
    final arbFiles = <_SourceFile>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File) continue;
      final path = entity.path.replaceAll(r'\', '/');
      if (path.endsWith('.arb')) {
        arbFiles.add(_SourceFile(path, entity.readAsStringSync()));
      } else if (path.endsWith('.dart') && !_isGenerated(path)) {
        files.add(_SourceFile(path, entity.readAsStringSync()));
      }
    }
    return _Project(files, arbFiles);
  }

  final List<_SourceFile> files;
  final List<_SourceFile> arbFiles;

  _SourceFile? file(String path) =>
      files.where((file) => file.path == path).firstOrNull;

  Iterable<_SourceFile> inFeatures() => files.where((file) => file.isFeature);

  Set<String> get features => {for (final file in inFeatures()) file.feature!};

  static bool _isGenerated(String path) =>
      path.endsWith('.g.dart') ||
      path.endsWith('.freezed.dart') ||
      path.startsWith('lib/core/l10n/gen/') ||
      path == generatedPath;
}

// ---------------------------------------------------------------------------
// Helpers

/// The Dart package name from pubspec.yaml, so the checks survive a rename.
final String _package = RegExp(
  r'^name:\s*(\S+)',
  multiLine: true,
).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1)!;

final RegExp _snakeCaseFile = RegExp(r'^[a-z][a-z0-9_]*\.dart$');
final RegExp _widgetClass = RegExp(
  r'class\s+(\w+)(?:<[^>{]*>)?\s+extends\s+(?:StatelessWidget|StatefulWidget)\b',
);

String _pascal(String snake) => snake
    .split('_')
    .where((part) => part.isNotEmpty)
    .map((part) => part[0].toUpperCase() + part.substring(1))
    .join();

bool _declares(_SourceFile file, String type) =>
    RegExp('\\b(?:class|enum|mixin|typedef)\\s+$type\\b')
        .hasMatch(file.content);

/// `lib/features/f/presentation/<screen>/...` → `<screen>` (not `shared`).
String? _screenOf(_SourceFile file) {
  final s = file.segments;
  if (file.layer != 'presentation' || s.length < 6 || s[4] == 'shared') {
    return null;
  }
  return s[4];
}

bool _isItemFile(String stem) =>
    stem.endsWith('_card') || stem.endsWith('_tile') || stem.endsWith('_item');

Iterable<_Violation> _matchLines(
  _SourceFile file,
  RegExp pattern,
  String rule,
  String message,
) sync* {
  for (final (number, line) in file.codeLines) {
    if (pattern.hasMatch(line)) {
      yield _Violation(file.path, number, rule, message);
    }
  }
}

// ---------------------------------------------------------------------------
// S01-S04: layout of lib/ and of every feature

Iterable<_Violation> _checkLayout(_Project project) sync* {
  const roots = {'main.dart', 'app', 'core', 'features'};
  for (final entity in Directory('lib').listSync()) {
    final name = entity.path.replaceAll(r'\', '/').split('/').last;
    if (!roots.contains(name)) {
      yield _Violation(
        'lib/$name',
        0,
        'S01',
        'lib/ holds only main.dart, app/, core/ and features/.',
      );
    }
  }
  for (final file in project.files) {
    if (!_snakeCaseFile.hasMatch(file.name)) {
      yield _Violation(file.path, 0, 'S02', 'File names are snake_case.');
    }
  }
  const layers = {'data', 'domain', 'presentation', 'di'};
  for (final file in project.inFeatures()) {
    final s = file.segments;
    if (s.length < 5 || !layers.contains(s[3])) {
      yield _Violation(
        file.path,
        0,
        'S03',
        'A feature holds only data/, domain/, presentation/ and di/.',
      );
    }
  }
}

// ---------------------------------------------------------------------------
// F01-F09: folders and file suffixes inside a feature

Iterable<_Violation> _checkFeatureFiles(_Project project) sync* {
  const folders = {
    'data': {
      'datasources': ['_remote_data_source', '_local_data_source'],
      'models': ['_model'],
      // Implementations of domain repositories or core ports.
      'repositories': ['_impl'],
    },
    'domain': {
      'entities': <String>[],
      'repositories': ['_repository'],
      'usecases': ['_use_case'],
    },
  };
  for (final file in project.inFeatures()) {
    final s = file.segments;
    final layer = file.layer;
    if (layer == 'data' || layer == 'domain') {
      final allowed = folders[layer]!;
      if (s.length != 6 || !allowed.containsKey(s[4])) {
        yield _Violation(
          file.path,
          0,
          'F01',
          '$layer/ holds only ${allowed.keys.map((k) => '$k/').join(', ')} '
              '(one level, no subfolders).',
        );
        continue;
      }
      final suffixes = allowed[s[4]]!;
      if (suffixes.isNotEmpty && !suffixes.any(file.stem.endsWith)) {
        yield _Violation(
          file.path,
          0,
          'F02',
          'Files in $layer/${s[4]}/ end with '
              '${suffixes.map((x) => '$x.dart').join(' or ')}.',
        );
      }
      if (s[4] == 'entities' &&
          (file.stem.endsWith('_model') || file.stem.endsWith('_entity'))) {
        yield _Violation(
          file.path,
          0,
          'F03',
          'Entities have no suffix: product.dart declares Product.',
        );
      }
    } else if (layer == 'di') {
      final expected = '${file.feature}_dependencies.dart';
      if (s.length != 5 || file.name != expected) {
        yield _Violation(file.path, 0, 'F04', 'di/ holds only $expected.');
      }
    }
    if (layer != 'di' && !_declares(file, _pascal(file.stem))) {
      yield _Violation(
        file.path,
        0,
        'F05',
        'The file must declare ${_pascal(file.stem)} (type named after the '
            'file).',
      );
    }
  }
}

// ---------------------------------------------------------------------------
// P01-P10: screen folders and the screen anatomy

Iterable<_Violation> _checkScreens(_Project project) sync* {
  final screens = <String, Set<String>>{}; // screen dir → files inside
  for (final file in project.inFeatures()) {
    if (file.layer != 'presentation') continue;
    final s = file.segments;
    if (s.length < 6) {
      yield _Violation(
        file.path,
        0,
        'P01',
        'presentation/ holds screen folders and shared/, no loose files.',
      );
      continue;
    }
    final screen = s[4];
    final rest = s.sublist(5).join('/');
    if (screen == 'shared') {
      if (s.length != 7 || s[5] != 'widgets') {
        yield _Violation(
          file.path,
          0,
          'P02',
          'presentation/shared/ holds only widgets/.',
        );
      }
      continue;
    }
    screens.putIfAbsent(s.sublist(0, 5).join('/'), () => {}).add(rest);
    final valid =
        rest == '${screen}_screen.dart' ||
        rest == 'cubit/${screen}_cubit.dart' ||
        rest == 'cubit/${screen}_state.dart' ||
        rest == 'bloc/${screen}_bloc.dart' ||
        rest == 'bloc/${screen}_event.dart' ||
        rest == 'bloc/${screen}_state.dart' ||
        (s.length == 7 && s[5] == 'widgets');
    if (!valid) {
      yield _Violation(
        file.path,
        0,
        'P03',
        'A screen folder holds ${screen}_screen.dart, '
            'cubit/${screen}_{cubit,state}.dart or '
            'bloc/${screen}_{bloc,event,state}.dart, and widgets/ only.',
      );
    }
  }
  for (final MapEntry(key: dir, value: files) in screens.entries) {
    final screen = dir.split('/').last;
    final hasCubit = files.contains('cubit/${screen}_cubit.dart');
    final hasBloc = files.contains('bloc/${screen}_bloc.dart');
    for (final required in [
      '${screen}_screen.dart',
      'widgets/${screen}_body.dart',
      if (hasCubit) 'cubit/${screen}_state.dart',
      if (hasBloc) ...[
        'bloc/${screen}_event.dart',
        'bloc/${screen}_state.dart',
      ],
    ]) {
      if (!files.contains(required)) {
        yield _Violation(
          '$dir/$required',
          0,
          'P04',
          'Every screen has ${screen}_screen.dart and widgets/'
              '${screen}_body.dart; a cubit comes with its state file, a '
              'bloc with its event and state files.',
        );
      }
    }
    if (hasCubit && hasBloc) {
      yield _Violation(
        dir,
        0,
        'P10',
        'A screen has one cubit or one bloc, not both.',
      );
    }
  }

  final layoutInScreen = RegExp(
    r'\b(Column|Row|Padding|Center|ListView|GridView|Text|SizedBox|Container|'
    r'Stack|SingleChildScrollView|CustomScrollView|Expanded|SafeArea)\(',
  );
  for (final file in project.files) {
    final screen = _screenOf(file);
    final isScreenFile = screen != null && file.name == '${screen}_screen.dart';
    if (!isScreenFile) {
      yield* _matchLines(
        file,
        RegExp(r'\bScaffold\('),
        'P05',
        'Only <screen>_screen.dart builds a Scaffold.',
      );
    } else {
      yield* _matchLines(
        file,
        layoutInScreen,
        'P06',
        'A screen file only wires BlocProvider, listener and Scaffold slots; '
            'build the layout in ${screen}_body.dart.',
      );
    }
    if (screen != null && file.name == '${screen}_app_bar.dart') {
      if (!file.content.contains('implements PreferredSizeWidget')) {
        yield _Violation(
          file.path,
          0,
          'P07',
          '${_pascal(file.stem)} implements PreferredSizeWidget.',
        );
      }
    }
    if (screen != null && file.name == '${screen}_listener.dart') {
      if (!RegExp(r'\b(Multi)?BlocListener\b').hasMatch(file.content)) {
        yield _Violation(
          file.path,
          0,
          'P08',
          'A listener file wraps its child in a BlocListener.',
        );
      }
    }
    if (screen != null && file.segments.contains('widgets')) {
      final ok = file.stem.startsWith('${screen}_') || _isItemFile(file.stem);
      if (!ok) {
        yield _Violation(
          file.path,
          0,
          'P09',
          'Widget files of a screen start with ${screen}_ (slots, sections, '
              'parts) or end with _card, _tile or _item (items).',
        );
      }
    }
  }
}

// ---------------------------------------------------------------------------
// W01-W04: one public widget per file, no private widgets or build helpers

Iterable<_Violation> _checkWidgets(_Project project) sync* {
  final buildHelper = RegExp(
    r'\b(?:Widget|List<Widget>|PreferredSizeWidget)\??\s+(_?[a-z]\w*)\s*\(',
  );
  for (final file in project.files) {
    final widgets = _widgetClass
        .allMatches(file.content)
        .map((match) => (match.group(1)!, match.start))
        .toList();
    for (final (name, offset) in widgets) {
      if (name.startsWith('_')) {
        yield _Violation(
          file.path,
          file.lineOf(offset),
          'W01',
          'No private widget classes: move $name to its own file.',
        );
      }
    }
    final public = widgets.where((w) => !w.$1.startsWith('_')).toList();
    final inWidgetFolder =
        (file.isFeature && file.layer == 'presentation') ||
        file.path.startsWith('lib/core/widgets/');
    if (inWidgetFolder && public.length > 1) {
      yield _Violation(
        file.path,
        file.lineOf(public[1].$2),
        'W02',
        'One widget per file: move ${public[1].$1} to its own file.',
      );
    }
    if (inWidgetFolder && public.isNotEmpty) {
      final expected = _pascal(file.stem);
      if (public.first.$1 != expected) {
        yield _Violation(
          file.path,
          file.lineOf(public.first.$2),
          'W03',
          'The widget is named after its file: $expected.',
        );
      }
    }
    for (final (number, line) in file.codeLines) {
      final match = buildHelper.firstMatch(line);
      if (match != null && match.group(1) != 'build') {
        yield _Violation(
          file.path,
          number,
          'W04',
          'No methods that return widgets (${match.group(1)}): make it a '
              'widget class in its own file.',
        );
      }
    }
  }
}

// ---------------------------------------------------------------------------
// I01-I08: the dependency rule

Iterable<_Violation> _checkImports(_Project project) sync* {
  final app = 'package:$_package/app/';
  final features = 'package:$_package/features/';
  for (final file in project.files) {
    for (final import in file.imports) {
      final number =
          file.lines.indexWhere((line) => line.contains("'$import'")) + 1;
      _Violation v(String rule, String message) =>
          _Violation(file.path, number, rule, message);

      if (import == 'package:flutter/material.dart' ||
          import == 'package:flutter/cupertino.dart') {
        yield v('I01', 'Import package:material_ui/material_ui.dart instead.');
      }
      if (file.isCore &&
          (import.startsWith(app) || import.startsWith(features))) {
        yield v('I02', 'core/ never imports app/ or features/.');
      }
      final feature = file.feature;
      if (feature == null) continue;

      if (import.startsWith(app) && import != '${app}router/app_routes.dart') {
        yield v(
          'I03',
          'Features import only app/router/app_routes.dart from app/.',
        );
      }
      if (import.startsWith(features)) {
        final parts = import.substring(features.length).split('/');
        if (parts.first != feature &&
            (parts.length < 2 || parts[1] != 'domain')) {
          yield v(
            'I04',
            'Other features are reachable only through their domain/ '
                '(${parts.first}/domain/...).',
          );
        }
        if (parts.first == feature && parts.length > 1) {
          final target = parts[1];
          final layer = file.layer;
          if (layer == 'domain' &&
              (target == 'data' || target == 'presentation')) {
            yield v('I05', 'domain/ never imports data/ or presentation/.');
          }
          if (layer == 'data' && target == 'presentation') {
            yield v('I06', 'data/ never imports presentation/.');
          }
          if (layer == 'presentation' && target == 'data') {
            yield v(
              'I07',
              'presentation/ never imports data/: go through a use case.',
            );
          }
        }
      }
      final layer = file.layer;
      const notInDomain = [
        'package:flutter/',
        'package:material_ui/',
        'package:dio/',
        'package:hive_ce',
        'package:flutter_bloc/',
        'package:flutter_secure_storage/',
        'package:go_router/',
        'dart:io',
        'dart:ui',
      ];
      if (layer == 'domain' && notInDomain.any(import.startsWith)) {
        yield v('I05', 'domain/ is pure Dart: no Flutter, Dio, Hive or bloc.');
      }
      const notInData = [
        'package:material_ui/',
        'package:flutter/widgets.dart',
        'package:flutter_bloc/',
        'package:go_router/',
      ];
      if (layer == 'data' && notInData.any(import.startsWith)) {
        yield v('I06', 'data/ has no UI or state-management imports.');
      }
      final notInPresentation = [
        'package:dio/',
        'package:hive_ce',
        'package:$_package/core/network/',
        'package:$_package/core/storage/',
      ];
      if (layer == 'presentation' && notInPresentation.any(import.startsWith)) {
        yield v('I07', 'presentation/ reaches data only through use cases.');
      }
      final inCubit =
          file.segments.length > 6 &&
          (file.segments[5] == 'cubit' || file.segments[5] == 'bloc');
      final notInCubit = [
        'package:material_ui/',
        'package:flutter/widgets.dart',
        'package:flutter/painting.dart',
        'package:flutter/services.dart',
        'package:go_router/',
        '${app}router/',
      ];
      if (inCubit && notInCubit.any(import.startsWith)) {
        yield v('I08', 'Cubits and blocs are pure: no widgets, no navigation.');
      }
      final screen = _screenOf(file);
      final isItem =
          screen != null &&
          file.segments.contains('widgets') &&
          !file.stem.startsWith('${screen}_') &&
          _isItemFile(file.stem);
      if (isItem &&
          (import.startsWith('package:flutter_bloc/') ||
              import == '${app}router/app_routes.dart')) {
        yield v(
          'I09',
          'Item widgets (_card, _tile, _item) are pure: data in, callbacks '
              'out; no cubit, no navigation.',
        );
      }
    }
  }
}

// ---------------------------------------------------------------------------
// C01-C08: code rules

Iterable<_Violation> _checkCode(_Project project) sync* {
  final hardcodedText = RegExp(
    r'''\bText\(\s*['"]|\b(?:tooltip|labelText|hintText|helperText|semanticLabel|semanticsLabel|title|message|label|confirmLabel|actionLabel)\s*:\s*['"]''',
  );
  final rawColor = RegExp(
    r'\bColors\.(?!transparent\b)|\bColor\(0x|\bColor\.from(?:ARGB|RGBO)\(',
  );
  final stringAsset = RegExp(
    r'''\b(?:Image\.asset|AssetImage|SvgPicture\.asset)\(\s*['"]''',
  );
  final stringNavigation = RegExp(
    r'\bcontext\.(?:go|push|replace|pushReplacement|goNamed|pushNamed)\(',
  );
  final physicalDirection = RegExp(
    r'\bAlignment\.(?:centerLeft|centerRight|topLeft|topRight|bottomLeft|bottomRight)\b'
    r'|\bTextAlign\.(?:left|right)\b|\bEdgeInsets\.fromLTRB\(',
  );
  final physicalInsets = RegExp(
    r'\b(?:EdgeInsets\.only|Positioned)\(([^()]*)\)',
  );
  for (final file in project.files) {
    final inUi =
        (file.isFeature && file.layer == 'presentation') ||
        file.path.startsWith('lib/core/widgets/');
    // Skeletons hold placeholder data that is painted as shapes, never
    // shown or read as text.
    if (inUi && !file.stem.endsWith('_skeleton')) {
      yield* _matchLines(
        file,
        hardcodedText,
        'C01',
        'No hardcoded UI text: add an ARB key and use context.l10n.',
      );
    }
    if (file.isFeature) {
      yield* _matchLines(
        file,
        rawColor,
        'C02',
        'No raw colors in features: use context.colors (AppColors).',
      );
      final isDialog =
          file.stem.endsWith('_dialog') || file.stem.endsWith('_sheet');
      if (!isDialog) {
        yield* _matchLines(
          file,
          RegExp(r'\bNavigator\.'),
          'C03',
          'Navigate with typed routes (XRoute().go(context)), not Navigator.',
        );
      }
      yield* _matchLines(
        file,
        stringNavigation,
        'C03',
        'Navigate with typed routes (XRoute().go(context)), not path strings.',
      );
    }
    yield* _matchLines(
      file,
      stringAsset,
      'C08',
      'Reference assets through AppImages, AppIcons or AppAnimations '
          '(core/theme/app_assets.dart, make assets), not string paths.',
    );
    yield* _matchLines(
      file,
      physicalDirection,
      'C04',
      'RTL: use AlignmentDirectional, TextAlign.start/end and '
          'EdgeInsetsDirectional.fromSTEB.',
    );
    for (final match in physicalInsets.allMatches(file.content)) {
      if (RegExp(r'\b(?:left|right)\s*:').hasMatch(match.group(1)!)) {
        yield _Violation(
          file.path,
          file.lineOf(match.start),
          'C04',
          'RTL: use EdgeInsetsDirectional.only(start/end) and '
              'PositionedDirectional.',
        );
      }
    }
    final inCubit = file.segments.contains('cubit');
    final inBloc = file.isFeature && file.segments.contains('bloc');
    if (inCubit) {
      // A bloc's handlers emit through their Emitter, which is safe.
      yield* _matchLines(
        file,
        RegExp(r'\bemit\('),
        'C05',
        'Cubits call safeEmit, never emit.',
      );
    }
    if (inCubit || inBloc) {
      yield* _matchLines(
        file,
        RegExp(
          r'\b(?:BuildContext|TextEditingController|GlobalKey|FocusNode)\b',
        ),
        'C06',
        'Cubits and blocs hold no UI objects: forms own controllers, widgets '
            'own context.',
      );
    }
  }
  for (final file in [...project.files, ...project.arbFiles]) {
    for (var i = 0; i < file.lines.length; i++) {
      if (file.lines[i].contains('TODO(scaffold)')) {
        yield _Violation(
          file.path,
          i + 1,
          'C07',
          'Unfinished scaffold: replace the placeholder, then delete the TODO.',
        );
      }
    }
  }
}

// ---------------------------------------------------------------------------
// D01-D04: dependency injection and routes are wired

Iterable<_Violation> _checkWiring(_Project project) sync* {
  final injection = project.file('lib/app/di/injection.dart');
  final routes = project.file('lib/app/router/app_routes.dart');
  final router = project.file('lib/app/router/app_router.dart');

  for (final feature in project.features) {
    final diPath = 'lib/features/$feature/di/${feature}_dependencies.dart';
    final di = project.file(diPath);
    final function = 'register${_pascal(feature)}Dependencies';
    if (di != null) {
      if (!di.content.contains('void $function()')) {
        yield _Violation(diPath, 0, 'D01', 'Declare void $function().');
      }
      if (injection != null && !injection.content.contains('$function();')) {
        yield _Violation(
          diPath,
          0,
          'D01',
          'Call $function() in lib/app/di/injection.dart.',
        );
      }
      final singletonCubit = RegExp(
        r'register(?:Lazy)?Singleton<(\w+(?:Cubit|Bloc))>',
      );
      for (final match in singletonCubit.allMatches(di.content)) {
        yield _Violation(
          diPath,
          di.lineOf(match.start),
          'D02',
          '${match.group(1)} must be registered with registerFactory: '
              'BlocProvider closes it with the screen.',
        );
      }
    }
    for (final cubit in project.inFeatures().where(
      (f) =>
          f.feature == feature &&
          (f.name.endsWith('_cubit.dart') || f.name.endsWith('_bloc.dart')),
    )) {
      final type = _pascal(cubit.stem);
      if (di == null || !di.content.contains('<$type')) {
        yield _Violation(
          cubit.path,
          0,
          'D03',
          'Register $type in $diPath (registerFactory).',
        );
      }
    }
  }
  final routing = '${routes?.content ?? ''}\n${router?.content ?? ''}';
  for (final file in project.inFeatures()) {
    final screen = _screenOf(file);
    if (screen == null || file.name != '${screen}_screen.dart') continue;
    final type = _pascal(file.stem);
    if (!RegExp('\\b$type\\(').hasMatch(routing)) {
      yield _Violation(
        file.path,
        0,
        'D04',
        'Give $type a typed route in lib/app/router/app_routes.dart.',
      );
    }
  }
}

// ---------------------------------------------------------------------------
// A01-A07: assets/ (rules in .claude/rules/assets.md, code in src/assets.dart)

Iterable<_Violation> _checkAssets(_Project project) sync* {
  for (final issue in checkAssets()) {
    yield _Violation(issue.path, 0, issue.rule, issue.message);
  }
  // Code only: a constant named in a comment is not a use.
  final sources = [
    for (final file in project.files)
      for (final (_, line) in file.codeLines) line,
  ].join('\n');
  for (final files in scanBundled().values) {
    for (final file in files) {
      final reference = '${file.folder.className}.${file.constant}';
      if (!RegExp('\\b${RegExp.escape(reference)}\\b').hasMatch(sources)) {
        yield _Violation(
          file.path,
          0,
          'A07',
          'Unused: no code reads $reference. Use it or delete the file.',
        );
      }
    }
  }
}
