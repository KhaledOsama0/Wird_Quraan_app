import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/cache_store.dart';
import '../../../../core/utils/result.dart';
import '../../domain/models/radio_station.dart';
import '../../domain/repositories/radio_repository.dart';

/// MP3Quran live radios repository mirroring `loadRadios` priority ordering
/// with TTL caching and offline error reporting.
class RadioRepositoryImpl implements RadioRepository {
  RadioRepositoryImpl({
    required this.dioClient,
    required this.cacheStore,
  });

  static const String _cacheKey = 'mp3quran_radios_ar_v1';
  static const Duration _ttl = Duration(hours: 12);

  final DioClient dioClient;
  final CacheStore cacheStore;

  @override
  Future<Result<List<RadioStation>>> getRadios({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = await cacheStore.getWithTtl(_cacheKey, _ttl);
      if (cached != null && !cached.isExpired) {
        final parsed = _parseCachedList(cached.rawJson);
        if (parsed.isNotEmpty) {
          return Success(parsed, fromCache: true);
        }
      }
    }

    try {
      final response = await dioClient.get(ApiEndpoints.radiosAr());
      final body = _decodeMap(response.data);
      final rawList = (body?['radios'] as List<dynamic>?) ?? const [];
      final rawStations = rawList
          .whereType<Map<String, dynamic>>()
          .map(RadioStation.fromJson)
          .toList(growable: false);
      final prioritized = RadioStation.prioritizeAndLimit(rawStations);
      if (prioritized.isEmpty) {
        return const Failure<List<RadioStation>>(AppStrings.radioStationsError);
      }
      await cacheStore.putWithTtl(
        _cacheKey,
        jsonEncode(prioritized.map((e) => e.toJson()).toList(growable: false)),
      );
      return Success(prioritized);
    } on DioException catch (e) {
      if (!forceRefresh) {
        final stale = await cacheStore.getStale(_cacheKey);
        if (stale != null) {
          final parsed = _parseCachedList(stale.rawJson);
          if (parsed.isNotEmpty) {
            return Success(parsed, fromCache: true);
          }
        }
      }
      final isOffline = e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout;
      return Failure<List<RadioStation>>(
        AppStrings.radioStationsError,
        isOffline: isOffline,
        statusCode: e.response?.statusCode,
        cause: e,
      );
    } catch (e) {
      if (!forceRefresh) {
        final stale = await cacheStore.getStale(_cacheKey);
        if (stale != null) {
          final parsed = _parseCachedList(stale.rawJson);
          if (parsed.isNotEmpty) {
            return Success(parsed, fromCache: true);
          }
        }
      }
      return Failure<List<RadioStation>>(
        AppStrings.radioStationsError,
        cause: e,
      );
    }
  }

  List<RadioStation> _parseCachedList(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(RadioStation.fromJson)
          .where((s) => s.name.isNotEmpty && s.url.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Map<String, dynamic>? _decodeMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is String && data.isNotEmpty) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map<String, dynamic>) return decoded;
      } catch (_) {}
    }
    return null;
  }
}
