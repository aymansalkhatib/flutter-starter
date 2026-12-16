/// App-level storage keys. Feature cache keys live in the feature's local
/// data source and are prefixed with the feature name (`products.list`).
abstract final class StorageKeys {
  // PreferencesStore
  static const String themeMode = 'theme_mode';
  static const String language = 'language';
  static const String installMarker = 'install_marker';
  static const String wipePending = 'session_wipe_pending';

  // SecureStore
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
}
