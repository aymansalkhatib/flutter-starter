import 'dart:convert';

import 'package:flutter_starter/core/error/exceptions.dart';
import 'package:hive_ce/hive_ce.dart';

/// A Hive box of strings with JSON helpers. Values are stored as JSON text,
/// so no Hive adapters or type ids are needed.
///
/// Every failure (I/O, corrupt JSON) is rethrown as [CacheException].
abstract class HiveStore {
  HiveStore(this._box);

  final Box<String> _box;

  String? read(String key) => _sync(() => _box.get(key));

  Future<void> write(String key, String value) =>
      _async(() => _box.put(key, value));

  Future<void> delete(String key) => _async(() => _box.delete(key));

  Future<void> clear() => _async(_box.clear);

  Map<String, dynamic>? readJson(String key) {
    final raw = read(key);
    if (raw == null) return null;
    return _sync(() => jsonDecode(raw) as Map<String, dynamic>);
  }

  List<Map<String, dynamic>>? readJsonList(String key) {
    final raw = read(key);
    if (raw == null) return null;
    return _sync(
      () => (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>(),
    );
  }

  Future<void> writeJson(String key, Object json) =>
      write(key, jsonEncode(json));

  T _sync<T>(T Function() action) {
    try {
      return action();
    } catch (error) {
      throw CacheException('Read failed in box "${_box.name}"', error);
    }
  }

  Future<void> _async(Future<Object?> Function() action) async {
    try {
      await action();
    } catch (error) {
      throw CacheException('Write failed in box "${_box.name}"', error);
    }
  }
}
