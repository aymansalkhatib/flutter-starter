/// Build-time configuration, injected with
/// `flutter run --dart-define-from-file=env/<name>.json` (see Makefile).
///
/// Every value is readable inside the compiled app: never put secrets here.
abstract final class Env {
  static const String name = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dummyjson.com',
  );

  /// Host of the relative image paths the API returns (`/uploads/a.png`).
  /// Empty: the API host. Models resolve paths with `resolveAssetUrl`.
  static const String _assetBaseUrl = String.fromEnvironment('ASSET_BASE_URL');

  static String get assetBaseUrl =>
      _assetBaseUrl.isEmpty ? apiBaseUrl : _assetBaseUrl;

  /// Prefill the demo sign-in form. Present in env/dev.json only.
  static const String demoUsername = String.fromEnvironment('DEMO_USERNAME');
  static const String demoPassword = String.fromEnvironment('DEMO_PASSWORD');

  /// How much of each HTTP call the debug console shows: `none`, `basic`
  /// (one line each), `headers` or `body` (secrets masked). Debug builds
  /// only; release builds never log.
  static const String logHttp = String.fromEnvironment(
    'LOG_HTTP',
    defaultValue: 'basic',
  );

  /// Cubit and Bloc logging: `none`, `changes` (events and field-by-field
  /// state changes) or `all` (also creation and closing). Debug builds only.
  static const String logBloc = String.fromEnvironment(
    'LOG_BLOC',
    defaultValue: 'changes',
  );

  /// Colors in the debug console. Turn off where escape codes show as text
  /// (logcat, Xcode).
  static const bool logColors = bool.fromEnvironment(
    'LOG_COLORS',
    defaultValue: true,
  );

  static bool get isProduction => name == 'prod';
}
