import 'dart:convert';

import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';

/// Abstraction for permanent and TTL-based JSON caching.
abstract interface class CacheStore {
  Future<String?> getPermanent(String key);
  Future<void> putPermanent(String key, String rawJson);

  Future<CachedPayload?> getWithTtl(String key, Duration ttl);
  Future<CachedPayload?> getStale(String key);
  Future<void> putWithTtl(String key, String rawJson);

  Future<void> clearAll();
  Future<int> permanentEntryCount();
  Future<int> ttlEntryCount();
}

class CachedPayload {
  const CachedPayload({
    required this.rawJson,
    required this.cachedAt,
    required this.isExpired,
  });

  final String rawJson;
  final DateTime cachedAt;
  final bool isExpired;
}

/// Hive CE implementation storing permanent Quran/Mushaf/Tafsir caches
/// separately from TTL-bounded timings/prayer caches.
class HiveCacheStore implements CacheStore {
  HiveCacheStore._(this._permanentBox, this._ttlBox);

  static const String permanentBoxName = 'ward_permanent_cache';
  static const String ttlBoxName = 'ward_ttl_cache';

  final Box<String> _permanentBox;
  final Box<String> _ttlBox;

  static Future<HiveCacheStore> init({String? directoryPath}) async {
    final path =
        directoryPath ?? (await getApplicationSupportDirectory()).path;
    Hive.init(path);
    final permanentBox = await Hive.openBox<String>(permanentBoxName);
    final ttlBox = await Hive.openBox<String>(ttlBoxName);
    return HiveCacheStore._(permanentBox, ttlBox);
  }

  @override
  Future<String?> getPermanent(String key) async {
    return _permanentBox.get(key);
  }

  @override
  Future<void> putPermanent(String key, String rawJson) async {
    await _permanentBox.put(key, rawJson);
  }

  @override
  Future<CachedPayload?> getWithTtl(String key, Duration ttl) async {
    final entry = await getStale(key);
    if (entry == null) return null;
    final expired = DateTime.now().difference(entry.cachedAt) > ttl;
    return CachedPayload(
      rawJson: entry.rawJson,
      cachedAt: entry.cachedAt,
      isExpired: expired,
    );
  }

  @override
  Future<CachedPayload?> getStale(String key) async {
    final wrapped = _ttlBox.get(key);
    if (wrapped == null) return null;
    try {
      final decoded = jsonDecode(wrapped) as Map<String, dynamic>;
      final ts = (decoded['cachedAtMs'] as num).toInt();
      final payload = decoded['payload'] as String;
      return CachedPayload(
        rawJson: payload,
        cachedAt: DateTime.fromMillisecondsSinceEpoch(ts),
        isExpired: false,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> putWithTtl(String key, String rawJson) async {
    final envelope = jsonEncode({
      'cachedAtMs': DateTime.now().millisecondsSinceEpoch,
      'payload': rawJson,
    });
    await _ttlBox.put(key, envelope);
  }

  @override
  Future<void> clearAll() async {
    await _permanentBox.clear();
    await _ttlBox.clear();
  }

  @override
  Future<int> permanentEntryCount() async => _permanentBox.length;

  @override
  Future<int> ttlEntryCount() async => _ttlBox.length;

  Future<void> close() async {
    await _permanentBox.close();
    await _ttlBox.close();
  }
}
