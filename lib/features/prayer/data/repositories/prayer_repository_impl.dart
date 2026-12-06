import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/cache_store.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../../../core/utils/result.dart';
import '../../domain/models/prayer_day.dart';
import '../../domain/repositories/prayer_repository.dart';
import '../local/adhan_local_calculator.dart';

/// Repository for AlAdhan monthly/daily prayer timings & Qibla with full-month
/// offline caching and local `adhan_dart` astronomical fallback.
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
  static const Duration _monthTtl = Duration(days: 35);
  static const Duration _qiblaTtl = Duration(days: 30);

  @override
  Future<Result<PrayerDay>> getTimingsByCity({
    required String city,
    required String country,
    required int method,
    int school = 0,
    DateTime? date,
  }) async {
    final cleanCity = city.trim();
    final cleanCountry = country.trim();
    if (cleanCity.isEmpty || cleanCountry.isEmpty) {
      return const Failure('اكتب اسم المدينة والدولة أولًا.');
    }

    final targetDate = date ?? DateTime.now();
    final targetKey = ArabicTextUtils.alAdhanDate(targetDate);

    // 1. Prefer cached/network monthly calendar so the whole month is cached offline.
    final monthRes = await getMonthTimingsByCity(
      city: cleanCity,
      country: cleanCountry,
      method: method,
      school: school,
      year: targetDate.year,
      month: targetDate.month,
    );
    if (monthRes case Success<List<PrayerDay>>(:final data, :final fromCache)) {
      final matched = _findDayInMonth(data, targetDate, targetKey);
      if (matched != null) {
        return Success(matched, fromCache: fromCache);
      }
    }

    // 2. Fall back to single-day timings endpoint / cache.
    final schoolKey = school == 0 ? '' : ':$school';
    final cacheKey = 'aladhan:city:$targetKey:$cleanCity:$cleanCountry:$method$schoolKey';
    final url = ApiEndpoints.timingsByCity(
      dateDdMmYyyy: targetKey,
      city: cleanCity,
      country: cleanCountry,
      method: method,
      school: school,
    );
    final singleRes = await _getPrayerDayWithCache(url: url, cacheKey: cacheKey);
    if (singleRes case Success<PrayerDay>()) {
      return singleRes;
    }

    // 3. Final offline fallback: compute locally using adhan_dart if preset coords are known.
    final preset = PrayerCityPreset.findMatch(cleanCity, cleanCountry);
    if (preset != null) {
      return Success(
        AdhanLocalCalculator.computeDay(
          latitude: preset.latitude,
          longitude: preset.longitude,
          date: targetDate,
          method: method,
          school: school,
        ),
        fromCache: true,
      );
    }

    return singleRes;
  }

  @override
  Future<Result<PrayerDay>> getTimingsByCoords({
    required double latitude,
    required double longitude,
    required int method,
    int school = 0,
    DateTime? date,
  }) async {
    final targetDate = date ?? DateTime.now();
    final targetKey = ArabicTextUtils.alAdhanDate(targetDate);

    // 1. Prefer monthly calendar so the whole month works offline.
    final monthRes = await getMonthTimingsByCoords(
      latitude: latitude,
      longitude: longitude,
      method: method,
      school: school,
      year: targetDate.year,
      month: targetDate.month,
    );
    if (monthRes case Success<List<PrayerDay>>(:final data, :final fromCache)) {
      final matched = _findDayInMonth(data, targetDate, targetKey);
      if (matched != null) {
        return Success(matched, fromCache: fromCache);
      }
    }

    // 2. Single-day timings fallback.
    final schoolKey = school == 0 ? '' : ':$school';
    final cacheKey =
        'aladhan:coords:$targetKey:${latitude.toStringAsFixed(3)}:${longitude.toStringAsFixed(3)}:$method$schoolKey';
    final url = ApiEndpoints.timingsByCoords(
      dateDdMmYyyy: targetKey,
      latitude: latitude,
      longitude: longitude,
      method: method,
      school: school,
    );
    final singleRes = await _getPrayerDayWithCache(url: url, cacheKey: cacheKey);
    if (singleRes case Success<PrayerDay>()) {
      return singleRes;
    }

    // 3. Guaranteed offline fallback with adhan_dart.
    return Success(
      AdhanLocalCalculator.computeDay(
        latitude: latitude,
        longitude: longitude,
        date: targetDate,
        method: method,
        school: school,
      ),
      fromCache: true,
    );
  }

  @override
  Future<Result<List<PrayerDay>>> getMonthTimingsByCity({
    required String city,
    required String country,
    required int method,
    int school = 0,
    required int year,
    required int month,
  }) {
    final cleanCity = city.trim();
    final cleanCountry = country.trim();
    if (cleanCity.isEmpty || cleanCountry.isEmpty) {
      return Future.value(const Failure('اكتب اسم المدينة والدولة أولًا.'));
    }
    final ym = '$year-${month.toString().padLeft(2, '0')}';
    final cacheKey =
        'aladhan:cal:city:$ym:$cleanCity:$cleanCountry:$method:$school';
    final url = ApiEndpoints.calendarByCity(
      year: year,
      month: month,
      city: cleanCity,
      country: cleanCountry,
      method: method,
      school: school,
    );
    return _getMonthWithCache(url: url, cacheKey: cacheKey);
  }

  @override
  Future<Result<List<PrayerDay>>> getMonthTimingsByCoords({
    required double latitude,
    required double longitude,
    required int method,
    int school = 0,
    required int year,
    required int month,
  }) {
    final ym = '$year-${month.toString().padLeft(2, '0')}';
    final latKey = latitude.toStringAsFixed(3);
    final lonKey = longitude.toStringAsFixed(3);
    final cacheKey = 'aladhan:cal:coords:$ym:$latKey:$lonKey:$method:$school';
    final url = ApiEndpoints.calendarByCoords(
      year: year,
      month: month,
      latitude: latitude,
      longitude: longitude,
      method: method,
      school: school,
    );
    return _getMonthWithCache(url: url, cacheKey: cacheKey);
  }

  PrayerDay? _findDayInMonth(
    List<PrayerDay> days,
    DateTime targetDate,
    String targetKey,
  ) {
    for (final day in days) {
      if (day.gregorianDateKey == targetKey) return day;
    }
    final idx = targetDate.day - 1;
    if (idx >= 0 && idx < days.length) {
      return days[idx];
    }
    return null;
  }

  Future<Result<List<PrayerDay>>> _getMonthWithCache({
    required String url,
    required String cacheKey,
  }) async {
    final cached = await _cacheStore.getWithTtl(cacheKey, _monthTtl);
    if (cached != null && !cached.isExpired) {
      final decoded = _decodeMonthList(cached.rawJson);
      if (decoded != null) {
        return Success(decoded, fromCache: true);
      }
    }

    try {
      final response = await _dioClient.get(url);
      final json = response.data;
      if (json is! Map<String, dynamic> ||
          (json['code'] != 200 && json['status'] != 'OK') ||
          json['data'] is! List<dynamic>) {
        throw const FormatException('لم تصل بيانات صحيحة من الخدمة.');
      }
      final list = (json['data'] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(PrayerDay.fromJson)
          .toList(growable: false);
      if (list.isEmpty) {
        throw const FormatException('بيانات الشهر فارغة.');
      }
      await _cacheStore.putWithTtl(cacheKey, jsonEncode(json['data']));
      return Success(list);
    } on DioException catch (e) {
      if (cached != null) {
        final decoded = _decodeMonthList(cached.rawJson);
        if (decoded != null) {
          return Success(decoded, fromCache: true);
        }
      }
      return Failure(
        'تعذر جلب مواقيت الشهر: ${e.message ?? ''}'.trim(),
        isOffline: e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout,
        statusCode: e.response?.statusCode,
        cause: e,
      );
    } catch (e) {
      return Failure('تعذر جلب مواقيت الشهر: $e', cause: e);
    }
  }

  List<PrayerDay>? _decodeMonthList(String rawJson) {
    try {
      final list = jsonDecode(rawJson) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(PrayerDay.fromJson)
          .toList(growable: false);
    } catch (_) {
      return null;
    }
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
    } catch (_) {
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
      return Success(
        AdhanLocalCalculator.computeQibla(
          latitude: latitude,
          longitude: longitude,
        ),
        fromCache: true,
      );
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
