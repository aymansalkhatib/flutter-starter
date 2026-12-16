// Generates features and screens that already follow the project's rules,
// and wires them into DI, the router and the ARB files.
//
//   dart tool/scaffold.dart feature <feature> --entity <Entity>
//   dart tool/scaffold.dart screen <feature> <screen> [--bloc]
//
// Or through make: `make feature name=orders entity=Order`,
// `make screen feature=orders name=order_details` (add `kind=bloc` for a
// Bloc instead of a Cubit).
//
// The output compiles after `make gen`. Every place that needs a human or
// agent decision is marked `TODO(scaffold)`; `make structure` lists them
// until they are resolved.
import 'dart:convert';
import 'dart:io';

const String _usage = '''
Usage:
  dart tool/scaffold.dart feature <feature> --entity <Entity>
      A feature with a list screen of <Entity>, wired end to end: entity,
      model, remote data source, repository, use case, cubit, screen, DI,
      route and l10n keys.

  dart tool/scaffold.dart screen <feature> <screen> [--bloc]
      A screen inside an existing feature: screen, cubit (or with --bloc a
      bloc and its events), state, app bar and body, registered in the
      feature's DI and in the router.

Names: <feature> and <screen> in snake_case (plural for lists: orders,
order_details); <Entity> in PascalCase (Order).''';

void main(List<String> args) {
  if (!File('pubspec.yaml').existsSync()) _fail('Run from the project root.');
  try {
    final created = switch (args) {
      ['feature', final feature, '--entity', final entity] => _scaffoldFeature(
        _Names(feature, entity: entity),
      ),
      ['screen', final feature, final screen] => _scaffoldScreen(
        _Names(feature, screen: screen),
      ),
      ['screen', final feature, final screen, '--bloc'] => _scaffoldScreen(
        _Names(feature, screen: screen),
        bloc: true,
      ),
      _ => _fail(_usage),
    };
    final format = Process.runSync('dart', [
      'format',
      ...created.where((path) => path.endsWith('.dart')),
    ]);
    if (format.exitCode != 0) stderr.write(format.stderr);
    stdout
      ..writeln('Created or updated ${created.length} files:')
      ..writeAll(created.map((path) => '  $path\n'))
      ..writeln()
      ..writeln('Next:')
      ..writeln('  1. make gen        (l10n, freezed, json, routes)')
      ..writeln('  2. Resolve every TODO(scaffold): make structure lists them')
      ..writeln('  3. make check');
  } on _ScaffoldError catch (error) {
    _fail(error.message);
  }
}

Never _fail(String message) {
  stderr.writeln(message);
  exit(64);
}

final class _ScaffoldError implements Exception {
  _ScaffoldError(this.message);

  final String message;
}

// ---------------------------------------------------------------------------
// Names

final RegExp _snake = RegExp(r'^[a-z][a-z0-9]*(?:_[a-z0-9]+)*$');

/// The Dart package name from pubspec.yaml. Templates are written with
/// `package:$_templatePackage/` imports and rewritten to it.
final String _package = RegExp(
  r'^name:\s*(\S+)',
  multiLine: true,
).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1)!;
const String _templatePackage = 'flutter_starter';
final RegExp _pascalCase = RegExp(r'^[A-Z][A-Za-z0-9]*$');

final class _Names {
  _Names(this.feature, {String? screen, String? entity})
    : screen = screen ?? feature,
      entity = entity ?? '' {
    if (!_snake.hasMatch(feature)) {
      throw _ScaffoldError('Feature "$feature" must be snake_case.');
    }
    if (!_snake.hasMatch(this.screen)) {
      throw _ScaffoldError('Screen "${this.screen}" must be snake_case.');
    }
    if (entity != null && !_pascalCase.hasMatch(entity)) {
      throw _ScaffoldError('Entity "$entity" must be PascalCase.');
    }
  }

  final String feature;
  final String screen;
  final String entity;

  String get featurePascal => _pascal(feature);
  String get screenPascal => _pascal(screen);
  String get screenCamel => _camel(screen);
  String get entitySnake => _snakeOf(entity);
  String get entityCamel => _camel(entitySnake);

  String get featureDir => 'lib/features/$feature';
  String get screenDir => '$featureDir/presentation/$screen';
  String get routePath => screen.replaceAll('_', '-');

  /// `order_details` → `Order details`.
  String get screenWords {
    final words = screen.replaceAll('_', ' ');
    return words[0].toUpperCase() + words.substring(1);
  }

  String import(String path) => 'package:$_package/${path.substring(4)}';

  static String _pascal(String snake) => snake
      .split('_')
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join();

  static String _camel(String snake) {
    final pascal = _pascal(snake);
    return pascal[0].toLowerCase() + pascal.substring(1);
  }

  static String _snakeOf(String pascal) => pascal
      .replaceAllMapped(
        RegExp('(?<=[a-z0-9])([A-Z])'),
        (match) => '_${match.group(1)}',
      )
      .toLowerCase();
}

// ---------------------------------------------------------------------------
// Commands

List<String> _scaffoldFeature(_Names n) {
  if (Directory(n.featureDir).existsSync()) {
    throw _ScaffoldError('${n.featureDir} already exists.');
  }
  final f = n.featurePascal;
  final files = <String, String>{
    '${n.featureDir}/domain/entities/${n.entitySnake}.dart': _entity(n),
    '${n.featureDir}/domain/repositories/${n.feature}_repository.dart':
        _repository(n),
    '${n.featureDir}/domain/usecases/get_${n.feature}_use_case.dart': _useCase(
      n,
    ),
    '${n.featureDir}/data/models/${n.entitySnake}_model.dart': _model(n),
    '${n.featureDir}/data/datasources/${n.feature}_remote_data_source.dart':
        _remoteDataSource(n),
    '${n.featureDir}/data/repositories/${n.feature}_repository_impl.dart':
        _repositoryImpl(n),
    '${n.featureDir}/di/${n.feature}_dependencies.dart': _featureDi(n),
    '${n.screenDir}/${n.screen}_screen.dart': _listScreen(n),
    '${n.screenDir}/cubit/${n.screen}_state.dart': _listState(n),
    '${n.screenDir}/cubit/${n.screen}_cubit.dart': _listCubit(n),
    '${n.screenDir}/widgets/${n.screen}_listener.dart': _listListener(n),
    '${n.screenDir}/widgets/${n.screen}_app_bar.dart': _appBar(n),
    '${n.screenDir}/widgets/${n.screen}_body.dart': _listBody(n),
    '${n.screenDir}/widgets/${n.screen}_content.dart': _listContent(n),
    '${n.screenDir}/widgets/${n.entitySnake}_tile.dart': _tile(n),
  };
  _writeAll(files);
  return [
    ...files.keys,
    _wireInjection(n, 'register${f}Dependencies'),
    _wireRoute(n),
    ..._addArbKeys({
      '${n.screenCamel}Title': n.screenWords,
      '${n.screenCamel}EmptyTitle': 'No ${n.screenWords.toLowerCase()} yet',
    }),
  ];
}

List<String> _scaffoldScreen(_Names n, {bool bloc = false}) {
  final diPath = '${n.featureDir}/di/${n.feature}_dependencies.dart';
  if (!File(diPath).existsSync()) {
    throw _ScaffoldError(
      'Feature "${n.feature}" not found ($diPath). Create it first with '
      '`make feature`.',
    );
  }
  if (Directory(n.screenDir).existsSync()) {
    throw _ScaffoldError('${n.screenDir} already exists.');
  }
  final kind = bloc ? 'bloc' : 'cubit';
  final files = <String, String>{
    '${n.screenDir}/${n.screen}_screen.dart': _blankScreen(n, kind: kind),
    '${n.screenDir}/$kind/${n.screen}_state.dart': _blankState(n),
    if (bloc) ...{
      '${n.screenDir}/bloc/${n.screen}_event.dart': _blankEvent(n),
      '${n.screenDir}/bloc/${n.screen}_bloc.dart': _blankBloc(n),
    } else
      '${n.screenDir}/cubit/${n.screen}_cubit.dart': _blankCubit(n),
    '${n.screenDir}/widgets/${n.screen}_app_bar.dart': _appBar(n),
    '${n.screenDir}/widgets/${n.screen}_body.dart': _blankBody(n),
  };
  _writeAll(files);
  final type = '${n.screenPascal}${bloc ? 'Bloc' : 'Cubit'}';
  _edit(diPath, (source) {
    final end = source.lastIndexOf('}');
    final registration = '\n  sl.registerFactory<$type>($type.new);\n';
    return _addImport(
      source.substring(0, end).trimRight() +
          registration +
          source.substring(end),
      n.import('${n.screenDir}/$kind/${n.screen}_$kind.dart'),
    );
  });
  return [
    ...files.keys,
    diPath,
    _wireRoute(n),
    ..._addArbKeys({'${n.screenCamel}Title': n.screenWords}),
  ];
}

// ---------------------------------------------------------------------------
// Wiring

String _wireInjection(_Names n, String function) {
  const path = 'lib/app/di/injection.dart';
  const anchor = '  // scaffold:feature-registrations';
  _edit(path, (source) {
    if (!source.contains(anchor)) {
      throw _ScaffoldError('Anchor "$anchor" missing in $path.');
    }
    return _addImport(
      source.replaceFirst(anchor, '  $function();\n$anchor'),
      n.import('${n.featureDir}/di/${n.feature}_dependencies.dart'),
    );
  });
  return path;
}

String _wireRoute(_Names n) {
  const path = 'lib/app/router/app_routes.dart';
  const anchor = '    // scaffold:home-routes';
  final route = '${n.screenPascal}Route';
  _edit(path, (source) {
    if (!source.contains(anchor)) {
      throw _ScaffoldError('Anchor "$anchor" missing in $path.');
    }
    final withRoute = source.replaceFirst(
      anchor,
      "    TypedGoRoute<$route>(path: '${n.routePath}'),\n$anchor",
    );
    final routeClass =
        '''

class $route extends GoRouteData with \$$route {
  const $route();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ${n.screenPascal}Screen();
}
''';
    return _addImport(
      withRoute.trimRight() + routeClass,
      n.import('${n.screenDir}/${n.screen}_screen.dart'),
    );
  });
  return path;
}

/// Adds [entries] to both ARB files. English gets the text; other languages
/// get it too, flagged for translation.
List<String> _addArbKeys(Map<String, String> entries) {
  final paths = <String>[];
  for (final file in Directory('lib/core/l10n/arb').listSync()) {
    if (file is! File || !file.path.endsWith('.arb')) continue;
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final isTemplate = json['@@locale'] == 'en';
    for (final MapEntry(:key, :value) in entries.entries) {
      if (json.containsKey(key)) continue;
      json[key] = value;
      if (!isTemplate) {
        json['@$key'] = {
          'description': 'TODO(scaffold): translate from English.',
        };
      }
    }
    file.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(json)}\n',
    );
    paths.add(file.path.replaceAll(r'\', '/'));
  }
  return paths;
}

void _writeAll(Map<String, String> files) {
  for (final MapEntry(key: path, value: content) in files.entries) {
    final file = File(path);
    if (file.existsSync()) throw _ScaffoldError('$path already exists.');
    final source = content.replaceAll(
      'package:$_templatePackage/',
      'package:$_package/',
    );
    file
      ..createSync(recursive: true)
      ..writeAsStringSync(_sortImports(source));
  }
}

void _edit(String path, String Function(String source) change) {
  final file = File(path);
  file.writeAsStringSync(change(file.readAsStringSync()));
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

// ---------------------------------------------------------------------------
// Templates: feature (domain and data)

String _entity(_Names n) =>
    '''
import 'package:freezed_annotation/freezed_annotation.dart';

part '${n.entitySnake}.freezed.dart';

@freezed
abstract class ${n.entity} with _\$${n.entity} {
  // TODO(scaffold): replace the example fields with the real ones.
  const factory ${n.entity}({required int id, required String name}) =
      _${n.entity};
}
''';

String _repository(_Names n) =>
    '''
import 'package:flutter_starter/core/domain/result.dart';
import '${n.import('${n.featureDir}/domain/entities/${n.entitySnake}.dart')}';

abstract interface class ${n.featurePascal}Repository {
  Future<Result<List<${n.entity}>>> get${n.featurePascal}();
}
''';

String _useCase(_Names n) =>
    '''
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/domain/use_case.dart';
import '${n.import('${n.featureDir}/domain/entities/${n.entitySnake}.dart')}';
import '${n.import('${n.featureDir}/domain/repositories/${n.feature}_repository.dart')}';

class Get${n.featurePascal}UseCase
    implements UseCase<List<${n.entity}>, NoParams> {
  const Get${n.featurePascal}UseCase(this._repository);

  final ${n.featurePascal}Repository _repository;

  @override
  Future<Result<List<${n.entity}>>> call(NoParams params) =>
      _repository.get${n.featurePascal}();
}
''';

String _model(_Names n) =>
    '''
import '${n.import('${n.featureDir}/domain/entities/${n.entitySnake}.dart')}';
import 'package:freezed_annotation/freezed_annotation.dart';

part '${n.entitySnake}_model.freezed.dart';
part '${n.entitySnake}_model.g.dart';

/// JSON shape returned by the API. Field names mirror the JSON; [toEntity]
/// maps it into [${n.entity}].
@freezed
abstract class ${n.entity}Model with _\$${n.entity}Model {
  // TODO(scaffold): mirror the API's JSON fields.
  const factory ${n.entity}Model({required int id, required String name}) =
      _${n.entity}Model;

  const ${n.entity}Model._();

  factory ${n.entity}Model.fromJson(Map<String, dynamic> json) =>
      _\$${n.entity}ModelFromJson(json);

  ${n.entity} toEntity() => ${n.entity}(id: id, name: name);
}
''';

String _remoteDataSource(_Names n) =>
    '''
import 'package:flutter_starter/core/network/api_client.dart';
import '${n.import('${n.featureDir}/data/models/${n.entitySnake}_model.dart')}';

abstract interface class ${n.featurePascal}RemoteDataSource {
  Future<List<${n.entity}Model>> fetch${n.featurePascal}();
}

class ${n.featurePascal}RemoteDataSourceImpl
    implements ${n.featurePascal}RemoteDataSource {
  const ${n.featurePascal}RemoteDataSourceImpl(this._api);

  final ApiClient _api;

  // TODO(scaffold): set the real endpoint.
  static const String _${n.screenCamel}Path = '/${n.routePath}';

  @override
  Future<List<${n.entity}Model>> fetch${n.featurePascal}() async {
    final json = await _api.get<List<dynamic>>(_${n.screenCamel}Path);
    return json
        .cast<Map<String, dynamic>>()
        .map(${n.entity}Model.fromJson)
        .toList();
  }
}
''';

String _repositoryImpl(_Names n) =>
    '''
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/error/error_guard.dart';
import '${n.import('${n.featureDir}/data/datasources/${n.feature}_remote_data_source.dart')}';
import '${n.import('${n.featureDir}/domain/entities/${n.entitySnake}.dart')}';
import '${n.import('${n.featureDir}/domain/repositories/${n.feature}_repository.dart')}';

class ${n.featurePascal}RepositoryImpl implements ${n.featurePascal}Repository {
  const ${n.featurePascal}RepositoryImpl({required this._remote});

  final ${n.featurePascal}RemoteDataSource _remote;

  @override
  Future<Result<List<${n.entity}>>> get${n.featurePascal}() => guard(() async {
    final models = await _remote.fetch${n.featurePascal}();
    return models.map((model) => model.toEntity()).toList();
  });
}
''';

String _featureDi(_Names n) =>
    '''
import 'package:flutter_starter/core/di/service_locator.dart';
import '${n.import('${n.featureDir}/data/datasources/${n.feature}_remote_data_source.dart')}';
import '${n.import('${n.featureDir}/data/repositories/${n.feature}_repository_impl.dart')}';
import '${n.import('${n.featureDir}/domain/repositories/${n.feature}_repository.dart')}';
import '${n.import('${n.featureDir}/domain/usecases/get_${n.feature}_use_case.dart')}';
import '${n.import('${n.screenDir}/cubit/${n.screen}_cubit.dart')}';

/// Called once by `configureDependencies` (lib/app/di/injection.dart).
void register${n.featurePascal}Dependencies() {
  // Data
  sl.registerLazySingleton<${n.featurePascal}RemoteDataSource>(
    () => ${n.featurePascal}RemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<${n.featurePascal}Repository>(
    () => ${n.featurePascal}RepositoryImpl(remote: sl()),
  );

  // Domain
  sl.registerLazySingleton<Get${n.featurePascal}UseCase>(
    () => Get${n.featurePascal}UseCase(sl()),
  );

  // Presentation
  sl.registerFactory<${n.screenPascal}Cubit>(
    () => ${n.screenPascal}Cubit(get${n.featurePascal}: sl()),
  );
}
''';

// ---------------------------------------------------------------------------
// Templates: list screen (feature command)

String _listScreen(_Names n) =>
    '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/di/service_locator.dart';
import '${n.import('${n.screenDir}/cubit/${n.screen}_cubit.dart')}';
import '${n.import('${n.screenDir}/widgets/${n.screen}_app_bar.dart')}';
import '${n.import('${n.screenDir}/widgets/${n.screen}_body.dart')}';
import '${n.import('${n.screenDir}/widgets/${n.screen}_listener.dart')}';
import 'package:material_ui/material_ui.dart';

/// Route: `${n.screenPascal}Route` (`/${n.routePath}`).
class ${n.screenPascal}Screen extends StatelessWidget {
  const ${n.screenPascal}Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<${n.screenPascal}Cubit>()..load(),
      child: const ${n.screenPascal}Listener(
        child: Scaffold(
          appBar: ${n.screenPascal}AppBar(),
          body: ${n.screenPascal}Body(),
        ),
      ),
    );
  }
}
''';

String _listState(_Names n) =>
    '''
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import '${n.import('${n.featureDir}/domain/entities/${n.entitySnake}.dart')}';
import 'package:freezed_annotation/freezed_annotation.dart';

part '${n.screen}_state.freezed.dart';

@freezed
abstract class ${n.screenPascal}State with _\$${n.screenPascal}State {
  const factory ${n.screenPascal}State({
    @Default(ViewStatus.initial) ViewStatus status,
    @Default(<${n.entity}>[]) List<${n.entity}> items,
    Failure? failure,
  }) = _${n.screenPascal}State;
}
''';

String _listCubit(_Names n) =>
    '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/safe_emit.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/domain/use_case.dart';
import '${n.import('${n.featureDir}/domain/usecases/get_${n.feature}_use_case.dart')}';
import '${n.import('${n.screenDir}/cubit/${n.screen}_state.dart')}';

class ${n.screenPascal}Cubit extends Cubit<${n.screenPascal}State> {
  ${n.screenPascal}Cubit({required this._get${n.featurePascal}})
    : super(const ${n.screenPascal}State());

  final Get${n.featurePascal}UseCase _get${n.featurePascal};

  /// First load, retry and pull-to-refresh. Items on screen stay there
  /// while it runs, and after it fails.
  Future<void> load() async {
    if (state.status.isLoading) return;
    safeEmit(state.copyWith(status: ViewStatus.loading, failure: null));
    final result = await _get${n.featurePascal}(const NoParams());
    switch (result) {
      case Ok(:final value):
        safeEmit(state.copyWith(status: ViewStatus.success, items: value));
      case Err(:final failure):
        safeEmit(state.copyWith(status: ViewStatus.failure, failure: failure));
    }
  }
}
''';

String _listListener(_Names n) =>
    '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/l10n/failure_message.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/widgets/app_snackbar.dart';
import '${n.import('${n.screenDir}/cubit/${n.screen}_cubit.dart')}';
import '${n.import('${n.screenDir}/cubit/${n.screen}_state.dart')}';
import 'package:material_ui/material_ui.dart';

/// Side effects of [${n.screenPascal}Cubit]: a refresh that fails while
/// items are on screen keeps them and reports the error here.
class ${n.screenPascal}Listener extends StatelessWidget {
  const ${n.screenPascal}Listener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<${n.screenPascal}Cubit, ${n.screenPascal}State>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        final failure = state.failure;
        if (state.status.isFailure &&
            failure != null &&
            state.items.isNotEmpty) {
          AppSnackbar.showError(context, failure.message(context.l10n));
        }
      },
      child: child,
    );
  }
}
''';

String _listBody(_Names n) =>
    '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/widgets/app_empty_view.dart';
import 'package:flutter_starter/core/widgets/app_failure_view.dart';
import 'package:flutter_starter/core/widgets/app_loading_view.dart';
import '${n.import('${n.screenDir}/cubit/${n.screen}_cubit.dart')}';
import '${n.import('${n.screenDir}/cubit/${n.screen}_state.dart')}';
import '${n.import('${n.screenDir}/widgets/${n.screen}_content.dart')}';
import 'package:material_ui/material_ui.dart';

/// Picks the view for the current state. Data on screen wins over every
/// status, so a failed refresh never hides what the user already has.
class ${n.screenPascal}Body extends StatelessWidget {
  const ${n.screenPascal}Body({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<${n.screenPascal}Cubit, ${n.screenPascal}State>(
      builder: (context, state) {
        if (state.items.isNotEmpty) {
          return ${n.screenPascal}Content(items: state.items);
        }
        final cubit = context.read<${n.screenPascal}Cubit>();
        return switch (state.status) {
          ViewStatus.initial || ViewStatus.loading => const AppLoadingView(),
          ViewStatus.failure => AppFailureView(
            failure: state.failure ?? const UnexpectedFailure(),
            onRetry: cubit.load,
          ),
          ViewStatus.success => AppEmptyView(
            title: context.l10n.${n.screenCamel}EmptyTitle,
            actionLabel: context.l10n.commonRetry,
            onAction: cubit.load,
          ),
        };
      },
    );
  }
}
''';

String _listContent(_Names n) =>
    '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/theme/app_spacing.dart';
import '${n.import('${n.featureDir}/domain/entities/${n.entitySnake}.dart')}';
import '${n.import('${n.screenDir}/cubit/${n.screen}_cubit.dart')}';
import '${n.import('${n.screenDir}/widgets/${n.entitySnake}_tile.dart')}';
import 'package:material_ui/material_ui.dart';

/// The loaded screen: the list, with pull-to-refresh.
class ${n.screenPascal}Content extends StatelessWidget {
  const ${n.screenPascal}Content({required this.items, super.key});

  final List<${n.entity}> items;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: context.read<${n.screenPascal}Cubit>().load,
      child: ListView.separated(
        padding: AppSpacing.screen,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
        // TODO(scaffold): pass onTap to open a details screen, or delete this.
        itemBuilder: (context, index) =>
            ${n.entity}Tile(${n.entityCamel}: items[index]),
      ),
    );
  }
}
''';

String _tile(_Names n) =>
    '''
import '${n.import('${n.featureDir}/domain/entities/${n.entitySnake}.dart')}';
import 'package:material_ui/material_ui.dart';

/// One ${n.entity} in a list. An item widget: data in, tap out, no cubit.
class ${n.entity}Tile extends StatelessWidget {
  const ${n.entity}Tile({required this.${n.entityCamel}, this.onTap, super.key});

  final ${n.entity} ${n.entityCamel};
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(title: Text(${n.entityCamel}.name), onTap: onTap),
    );
  }
}
''';

// ---------------------------------------------------------------------------
// Templates: shared and blank screen (screen command)

String _appBar(_Names n) =>
    '''
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class ${n.screenPascal}AppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const ${n.screenPascal}AppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(title: Text(context.l10n.${n.screenCamel}Title));
  }
}
''';

String _blankScreen(_Names n, {String kind = 'cubit'}) =>
    '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/di/service_locator.dart';
import '${n.import('${n.screenDir}/$kind/${n.screen}_$kind.dart')}';
import '${n.import('${n.screenDir}/widgets/${n.screen}_app_bar.dart')}';
import '${n.import('${n.screenDir}/widgets/${n.screen}_body.dart')}';
import 'package:material_ui/material_ui.dart';

/// Route: `${n.screenPascal}Route` (`/${n.routePath}`).
class ${n.screenPascal}Screen extends StatelessWidget {
  const ${n.screenPascal}Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<${n.screenPascal}${kind == 'bloc' ? 'Bloc' : 'Cubit'}>(),
      child: const Scaffold(
        appBar: ${n.screenPascal}AppBar(),
        body: ${n.screenPascal}Body(),
      ),
    );
  }
}
''';

String _blankState(_Names n) =>
    '''
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part '${n.screen}_state.freezed.dart';

@freezed
abstract class ${n.screenPascal}State with _\$${n.screenPascal}State {
  // TODO(scaffold): add the screen's data and one status per operation.
  const factory ${n.screenPascal}State({
    @Default(ViewStatus.initial) ViewStatus status,
  }) = _${n.screenPascal}State;
}
''';

String _blankCubit(_Names n) =>
    '''
import 'package:flutter_bloc/flutter_bloc.dart';
import '${n.import('${n.screenDir}/cubit/${n.screen}_state.dart')}';

class ${n.screenPascal}Cubit extends Cubit<${n.screenPascal}State> {
  // TODO(scaffold): inject the use cases this screen needs, add its actions.
  ${n.screenPascal}Cubit() : super(const ${n.screenPascal}State());
}
''';

String _blankEvent(_Names n) =>
    '''
import 'package:freezed_annotation/freezed_annotation.dart';

part '${n.screen}_event.freezed.dart';

@freezed
sealed class ${n.screenPascal}Event with _\$${n.screenPascal}Event {
  // TODO(scaffold): one factory per user action or outside signal.
  const factory ${n.screenPascal}Event.started() = ${n.screenPascal}Started;
}
''';

String _blankBloc(_Names n) =>
    '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/event_transformers.dart';
import '${n.import('${n.screenDir}/bloc/${n.screen}_event.dart')}';
import '${n.import('${n.screenDir}/bloc/${n.screen}_state.dart')}';

/// A Bloc, for events that need concurrency rules (see
/// .claude/rules/state-management.md, "Cubit or Bloc").
class ${n.screenPascal}Bloc extends Bloc<${n.screenPascal}Event, ${n.screenPascal}State> {
  // TODO(scaffold): inject the use cases, handle each event with the
  // transformer it needs: droppable, restartable, sequential,
  // debounceRestartable (core/bloc/event_transformers.dart).
  ${n.screenPascal}Bloc() : super(const ${n.screenPascal}State()) {
    on<${n.screenPascal}Started>(
      (event, emit) {},
      transformer: droppable(),
    );
  }
}
''';

String _blankBody(_Names n) =>
    '''
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/widgets/app_max_width.dart';
import 'package:material_ui/material_ui.dart';

class ${n.screenPascal}Body extends StatelessWidget {
  const ${n.screenPascal}Body({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: AppSpacing.screen,
      child: AppMaxWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            // TODO(scaffold): replace with the screen's sections
            // (${n.screen}_header.dart, ${n.screen}_<name>_section.dart...).
            Text(context.l10n.${n.screenCamel}Title),
          ],
        ),
      ),
    );
  }
}
''';
