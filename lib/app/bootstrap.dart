import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/app/app.dart';
import 'package:flutter_starter/app/di/injection.dart';
import 'package:flutter_starter/core/bloc/app_bloc_observer.dart';
import 'package:flutter_starter/core/config/env.dart';
import 'package:flutter_starter/core/logging/app_logger.dart';

/// Starts the app: error hooks first, then dependencies, then the first
/// frame. Anything that must exist before the UI belongs in
/// `configureDependencies`, not here.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.error(
      'Flutter framework error',
      error: details.exception,
      stackTrace: details.stack,
    );
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    AppLogger.error('Uncaught error', error: error, stackTrace: stackTrace);
    return true;
  };
  Bloc.observer = AppBlocObserver(level: BlocLogLevel.parse(Env.logBloc));

  await configureDependencies();

  runApp(const App());
}
