import 'package:flutter_starter/core/storage/hive_store.dart';
import 'package:hive_ce/hive_ce.dart';

/// Offline copies of server data, owned by local data sources.
/// Wiped on sign-out by `SessionManager.end`, so no user data outlives a
/// session. Keys are prefixed with the feature name: `products.list`.
class CacheStore extends HiveStore {
  CacheStore(super._box);

  static Future<CacheStore> open() async =>
      CacheStore(await Hive.openBox<String>('cache'));
}
