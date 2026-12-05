import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/cache_store.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../../../core/utils/result.dart';
import '../../domain/models/prayer_day.dart';
import '../../domain/repositories/prayer_repository.dart';

/// Repository for AlAdhan prayer timings and Qibla direction with TTL caching.
class PrayerRepositoryImpl implements PrayerRepository {
  PrayerRepositoryImpl({
    required this.dioClient,
    required this.cacheStore,
  });

  final DioClient dioClient;
  final CacheStore cacheStore;

  DioClient get _dioClient => dioClient;
  CacheStore get _cacheStore => cacheStore;

  static const Duration _timingsTtl = Duration(hours: 12);
  static const Duration _qiblaTtl = Duration(days: 30);

  @override
  Future<Result<PrayerDay>> getTimingsByCity({
    required String city,
    required String country,
    required int method,
    DateTime? date,
  }) async {
    final cleanCity = city.trim();
    final cleanCountry = country.trim();
    if (cleanCity.isEmpty || cleanCountry.isEmpty) {
      return const Failure('اكتب اسم المدينة والدولة أولًا.');
    }

    final dateStr = ArabicTextUtils.alAdhanDate(date);
    final cacheKey = 'aladhan:city:$dateStr:$cleanCity:$cleanCountry:$method';
    final url = ApiEndpoints.timingsByCity(
      dateDdMmYyyy: dateStr,
      city: cleanCity,
      country: cleanCountry,
      method: method,
    );

    return _getPrayerDayWithCache(url: url, cacheKey: cacheKey);
  }

  @override
  Future<Result<PrayerDay>> getTimingsByCoords({
    required double latitude,
    required double longitude,
    required int method,
    DateTime? date,
  }) async {
    final dateStr = ArabicTextUtils.alAdhanDate(date);
    final cacheKey =
        'aladhan:coords:$dateStr:${latitude.toStringAsFixed(3)}:${longitude.toStringAsFixed(3)}:$method';
    final url = ApiEndpoints.timingsByCoords(
      dateDdMmYyyy: dateStr,
      latitude: latitude,
      longitude: longitude,
      method: method,
    );

    return _getPrayerDayWithCache(url: url, cacheKey: cacheKey);
  }

  Future<Result<PrayerDay>> _getPrayerDayWithCache({
    required String url,
    required String cacheKey,
  }) async {
    final cached = await _cacheStore.getWithTtl(cacheKey, _timingsTtl);
    if (cached != null && !cached.isExpired) {
      try {
        return Success(
          PrayerDay.fromJson(jsonDecode(cached.rawJson) as Map<String, dynamic>),
          fromCache: true,
        );
      } catch (_) {}
    }

    try {
      final data = await _fetchAlAdhanData(url);
      final day = PrayerDay.fromJson(data);
      await _cacheStore.putWithTtl(cacheKey, jsonEncode(data));
      return Success(day);
    } on DioException catch (e) {
      if (cached != null) {
        try {
          return Success(
            PrayerDay.fromJson(
              jsonDecode(cached.rawJson) as Map<String, dynamic>,
            ),
            fromCache: true,
          );
        } catch (_) {}
      }
      return Failure(
        'تعذر جلب المواقيت: ${e.message ?? ''}'.trim(),
        isOffline: e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout,
        statusCode: e.response?.statusCode,
        cause: e,
      );
    } catch (e) {
      return Failure('تعذر جلب المواقيت: $e', cause: e);
    }
  }

  @override
  Future<Result<QiblaDirection>> getQibla({
    required double latitude,
    required double longitude,
  }) async {
    final cacheKey =
        'aladhan:qibla:${latitude.toStringAsFixed(3)}:${longitude.toStringAsFixed(3)}';
    final cached = await _cacheStore.getWithTtl(cacheKey, _qiblaTtl);
    if (cached != null && !cached.isExpired) {
      try {
        return Success(
          QiblaDirection.fromJson(
            jsonDecode(cached.rawJson) as Map<String, dynamic>,
          ),
          fromCache: true,
        );
      } catch (_) {}
    }

    try {
      final data = await _fetchAlAdhanData(
        ApiEndpoints.qibla(latitude, longitude),
      );
      final qibla = QiblaDirection.fromJson(data);
      await _cacheStore.putWithTtl(cacheKey, jsonEncode(data));
      return Success(qibla);
    } on DioException catch (e) {
      if (cached != null) {
        try {
          return Success(
            QiblaDirection.fromJson(
              jsonDecode(cached.rawJson) as Map<String, dynamic>,
            ),
            fromCache: true,
          );
        } catch (_) {}
      }
      return Failure(
        'تعذر حساب اتجاه القبلة.',
        isOffline: e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout,
        statusCode: e.response?.statusCode,
        cause: e,
      );
    } catch (e) {
      return Failure(e.toString(), cause: e);
    }
  }

  Future<Map<String, dynamic>> _fetchAlAdhanData(String url) async {
    final response = await _dioClient.get(url);
    final json = response.data;
    if (json is! Map<String, dynamic> ||
        (json['code'] != 200 && json['status'] != 'OK') ||
        json['data'] is! Map<String, dynamic>) {
      throw const FormatException('لم تصل بيانات صحيحة من الخدمة.');
    }
    return json['data'] as Map<String, dynamic>;
  }
}
