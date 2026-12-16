import 'package:flutter_starter/core/storage/hive_store.dart';
import 'package:hive_ce/hive_ce.dart';

/// Non-sensitive user preferences (theme, language, onboarding flags).
/// Survives sign-out. Keys: `StorageKeys`.
class PreferencesStore extends HiveStore {
  PreferencesStore(super._box);

  static Future<PreferencesStore> open() async =>
      PreferencesStore(await Hive.openBox<String>('preferences'));
}
