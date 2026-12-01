import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// A generic cache service that wraps GetStorage for persistent data caching.
/// Provides TTL-based cache expiry and typed access.
///
/// Usage:
/// ```dart
/// final cache = CacheService.to;
/// await cache.set('temples', data, ttl: Duration(hours: 1));
/// final cached = await cache.get<List>('temples');
/// ```
class CacheService extends GetxService {
  static CacheService get to => Get.find();

  late final GetStorage _box;
  static const _prefix = 'cache_';
  static const _tsPrefix = 'cache_ts_';

  Future<CacheService> init() async {
    _box = GetStorage('app_cache');
    return this;
  }

  /// Store a value in cache with optional TTL.
  Future<void> set(String key, dynamic value, {Duration? ttl}) async {
    try {
      await _box.write('$_prefix$key', jsonEncode(value));
      if (ttl != null) {
        await _box.write(
          '$_tsPrefix$key',
          DateTime.now().add(ttl).millisecondsSinceEpoch,
        );
      }
    } catch (e) {
      debugPrint('[Cache] Set error for $key: $e');
    }
  }

  /// Retrieve a cached value. Returns null if expired or missing.
  T? get<T>(String key) {
    try {
      // Check TTL
      final expiryMs = _box.read('$_tsPrefix$key') as int?;
      if (expiryMs != null) {
        if (DateTime.now().millisecondsSinceEpoch > expiryMs) {
          _box.remove('$_prefix$key');
          _box.remove('$_tsPrefix$key');
          return null;
        }
      }

      final raw = _box.read('$_prefix$key');
      if (raw == null) return null;

      final decoded = jsonDecode(raw as String);
      if (T == List || T == List<Map>) {
        if (decoded is List) return decoded as T;
      }
      if (T == Map || T == Map<String, dynamic>) {
        if (decoded is Map) return decoded as T;
      }
      if (T == String) return decoded.toString() as T;
      return decoded as T;
    } catch (e) {
      debugPrint('[Cache] Get error for $key: $e');
      return null;
    }
  }

  /// Check if a key exists and is not expired.
  bool has(String key) {
    final expiryMs = _box.read('$_tsPrefix$key') as int?;
    if (expiryMs != null && DateTime.now().millisecondsSinceEpoch > expiryMs) {
      return false;
    }
    return _box.read('$_prefix$key') != null;
  }

  /// Remove a specific cached key.
  Future<void> remove(String key) async {
    await _box.remove('$_prefix$key');
    await _box.remove('$_tsPrefix$key');
  }

  /// Clear all cached data.
  Future<void> clearAll() async {
    final keys = _box.getKeys().where((k) => (k as String).startsWith(_prefix));
    for (final key in keys) {
      await _box.remove(key);
    }
    final tsKeys = _box.getKeys().where((k) => (k as String).startsWith(_tsPrefix));
    for (final key in tsKeys) {
      await _box.remove(key);
    }
  }
}
