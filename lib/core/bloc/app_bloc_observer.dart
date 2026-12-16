import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/logging/app_logger.dart';
import 'package:flutter_starter/core/logging/log_masking.dart';
import 'package:flutter_starter/core/logging/log_style.dart';
import 'package:flutter_starter/core/logging/state_diff.dart';

/// How much the debug console shows of cubits and blocs: `LOG_BLOC` in
/// env/*.json.
enum BlocLogLevel {
  /// Errors only.
  none,

  /// Events, and every state change as the fields that changed.
  changes,

  /// Also each cubit and bloc being created and closed (a cubit that is
  /// never closed shows up here).
  all;

  /// Unknown values fall back to [changes].
  static BlocLogLevel parse(String value) => values.firstWhere(
    (level) => level.name == value.trim().toLowerCase(),
    orElse: () => changes,
  );
}

/// Shows what every cubit and bloc does, in the debug console:
///
/// ```
/// BLOC  ⊕ ProductsCubit
/// BLOC  ◆ ProductsCubit
///         products.status: initial → loading
/// BLOC  ◇ ProductsSearchBloc ← ProductsSearchQueryChanged(query: phone)
/// BLOC  ◆ ProductsSearchBloc ⇐ ProductsSearchQueryChanged
///         results.items: [] → [10 items]
/// BLOC  ⊖ ProductsCubit
/// ```
///
/// A change prints only the fields that changed ([StateDiff]), so a list of
/// 200 products reads `[200 items]`, not 200 products. Sensitive fields
/// (`password`, `token`, `otpCode`...) are masked in events and changes
/// ([LogMasking]). Nothing is computed outside debug builds; errors thrown
/// inside a cubit or bloc are reported in every build.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver({this.level = BlocLogLevel.changes});

  final BlocLogLevel level;

  bool get _changes => AppLogger.enabled && level != BlocLogLevel.none;

  bool get _lifecycle => AppLogger.enabled && level == BlocLogLevel.all;

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    if (_lifecycle) {
      _trace(LogStyle.grey('⊕ ${bloc.runtimeType}'));
    }
  }

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    if (_changes) {
      _trace(
        '${LogStyle.blue('◇')} ${LogStyle.bold('${bloc.runtimeType}')} '
        '${LogStyle.grey('←')} ${_cut(LogMasking.text('$event'))}',
      );
    }
  }

  /// Cubits: every [Change]. Blocs report theirs in [onTransition], with
  /// the event that caused it.
  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    if (_changes && bloc is! Bloc) {
      _logChange('${bloc.runtimeType}', change.currentState, change.nextState);
    }
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    if (_changes) {
      _logChange(
        '${bloc.runtimeType} ${LogStyle.grey('⇐ ${transition.event.runtimeType}')}',
        transition.currentState,
        transition.nextState,
      );
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    AppLogger.error(
      'Error in ${bloc.runtimeType}',
      error: error,
      stackTrace: stackTrace,
      tag: 'Bloc',
    );
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    if (_lifecycle) {
      _trace(LogStyle.grey('⊖ ${bloc.runtimeType}'));
    }
  }

  void _logChange(String name, Object? previous, Object? next) {
    const maxLines = 12;
    final changes = StateDiff.changes(previous, next);
    _trace('${LogStyle.magenta('◆')} ${LogStyle.bold(name)}', [
      for (final change in changes.take(maxLines))
        if (_isSensitive(change.path))
          '${LogStyle.cyan('${change.path}:')} ${LogStyle.grey('${LogMasking.mask} (changed)')}'
        else
          [
            if (change.path.isNotEmpty) LogStyle.cyan('${change.path}:'),
            LogStyle.grey(LogMasking.text(change.before)),
            LogStyle.grey('→'),
            LogStyle.green(LogMasking.text(change.after)),
          ].join(' '),
      if (changes.length > maxLines)
        LogStyle.grey('… ${changes.length - maxLines} more'),
    ]);
  }

  void _trace(String message, [List<String> details = const []]) =>
      AppLogger.trace(LogStyle.magenta('BLOC'), message, details: details);

  /// `session.accessToken` is sensitive: its last segment is.
  static bool _isSensitive(String path) =>
      path.isNotEmpty && LogMasking.isSensitive(path.split('.').last);

  static String _cut(String text) =>
      text.length <= 160 ? text : '${text.substring(0, 160)}…';
}
