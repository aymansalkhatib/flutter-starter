import 'package:get_it/get_it.dart';

/// The app's single service locator.
///
/// Registrations: `lib/app/di/injection.dart` (core services) and
/// `features/<feature>/di/<feature>_dependencies.dart` (one per feature).
/// Widgets touch it in one place only: the screen's `BlocProvider.create`.
final GetIt sl = GetIt.instance;
