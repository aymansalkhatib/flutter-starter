import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted storage (iOS Keychain, Android Keystore). The only place where
/// secrets such as tokens may be persisted. Keys: `StorageKeys`.
class SecureStore {
  const SecureStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<void> delete(String key) => _storage.delete(key: key);
}
