import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/cache_store.dart';
import '../../../../core/utils/result.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/mushaf_page.dart';
import '../../domain/models/surah.dart';
import '../../domain/repositories/quran_repository.dart';

/// Repository for AlQuran Cloud endpoints mirroring `sw.js` permanent
/// cache-first + background refresh behavior.
class QuranRepositoryImpl implements QuranRepository {
  QuranRepositoryImpl({
    required this.dioClient,
    required this.cacheStore,
    this.enableBackgroundRefresh = true,
  });

  final DioClient dioClient;
  final CacheStore cacheStore;
  final bool enableBackgroundRefresh;

  DioClient get _dioClient => dioClient;
  CacheStore get _cacheStore => cacheStore;

  static const String _surahListCacheKey = 'alquran:surahs';
  static const Duration _searchTtl = Duration(days: 7);

  @override
  Future<Result<List<Surah>>> getSurahList() async {
    final cachedRaw = await _cacheStore.getPermanent(_surahListCacheKey);
    if (cachedRaw != null) {
      try {
        final parsed = _parseSurahList(jsonDecode(cachedRaw));
        if (enableBackgroundRefresh) {
          unawaited(_refreshSurahList());
        }
        return Success(parsed, fromCache: true);
      } catch (_) {
        // Fall through to network fetch if cached entry was corrupted.
      }
    }

    try {
      final data = await _fetchAlQuranData(ApiEndpoints.surahList());
      final surahs = _parseSurahList(data);
      if (surahs.length != 114) {
        return const Failure('قائمة السور غير مكتملة.');
      }
      await _cacheStore.putPermanent(_surahListCacheKey, jsonEncode(data));
      return Success(surahs);
    } on DioException catch (e) {
      return _mapDioFailure(e);
    } catch (e) {
      return Failure(e.toString(), cause: e);
    }
  }

  Future<void> _refreshSurahList() async {
    try {
      final data = await _fetchAlQuranData(ApiEndpoints.surahList());
      final surahs = _parseSurahList(data);
      if (surahs.length == 114) {
        await _cacheStore.putPermanent(_surahListCacheKey, jsonEncode(data));
      }
    } catch (_) {
      // Silent background refresh failure matching sw.js.
    }
  }

  @override
  Future<Result<SurahDetail>> getSurah(
    int surahNumber, {
    String? edition,
  }) async {
    final editionKey = (edition != null && edition.isNotEmpty) ? edition : 'ar';
    final cacheKey = 'alquran:surah:$surahNumber:$editionKey';
    final url = ApiEndpoints.surah(surahNumber, edition);

    final cachedRaw = await _cacheStore.getPermanent(cacheKey);
    if (cachedRaw != null) {
      try {
        final detail =
            SurahDetail.fromJson(jsonDecode(cachedRaw) as Map<String, dynamic>);
        if (enableBackgroundRefresh) {
          unawaited(_refreshPermanentObject(url, cacheKey));
        }
        return Success(detail, fromCache: true);
      } catch (_) {}
    }

    try {
      final data = await _fetchAlQuranData(url);
      if (data is! Map<String, dynamic> || data['ayahs'] is! List) {
        return const Failure('بيانات الآيات غير مكتملة.');
      }
      final detail = SurahDetail.fromJson(data);
      await _cacheStore.putPermanent(cacheKey, jsonEncode(data));
      return Success(detail);
    } on DioException catch (e) {
      return _mapDioFailure(e);
    } catch (e) {
      return Failure(e.toString(), cause: e);
    }
  }

  @override
  Future<Result<MushafPage>> getMushafPage(int pageNumber) async {
    final page = pageNumber.clamp(1, 604);
    final cacheKey = 'alquran:page:$page:quran-uthmani';
    final url = ApiEndpoints.mushafPage(page);

    final cachedRaw = await _cacheStore.getPermanent(cacheKey);
    if (cachedRaw != null) {
      try {
        final parsed =
            MushafPage.fromJson(jsonDecode(cachedRaw) as Map<String, dynamic>);
        if (enableBackgroundRefresh) {
          unawaited(_refreshPermanentObject(url, cacheKey));
        }
        return Success(parsed, fromCache: true);
      } catch (_) {}
    }

    try {
      final data = await _fetchAlQuranData(url);
      if (data is! Map<String, dynamic> ||
          data['ayahs'] is! List ||
          (data['ayahs'] as List).isEmpty) {
        return const Failure('لم تصل آيات هذه الصفحة.');
      }
      final parsed = MushafPage.fromJson(data);
      await _cacheStore.putPermanent(cacheKey, jsonEncode(data));
      return Success(parsed);
    } on DioException catch (e) {
      return _mapDioFailure(e);
    } catch (e) {
      return Failure(e.toString(), cause: e);
    }
  }

  @override
  Future<Result<List<QuranSearchMatch>>> searchQuran(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      return const Failure('اكتب حرفين على الأقل للبحث.');
    }

    final cacheKey = 'alquran:search:$trimmed';
    try {
      final response = await _dioClient.get(ApiEndpoints.searchQuran(trimmed));
      final body = response.data;
      if (body is! Map<String, dynamic>) {
        return const Failure('لم تصل بيانات صحيحة من الخدمة.');
      }
      final data = body['data'];
      final rawMatches =
          (data is Map<String, dynamic> ? data['matches'] : null)
                  as List<dynamic>? ??
              const [];
      final matches = rawMatches
          .map((e) => QuranSearchMatch.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
      await _cacheStore.putWithTtl(cacheKey, jsonEncode(rawMatches));
      return Success(matches);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return const Success(<QuranSearchMatch>[]);
      }
      final stale = await _cacheStore.getWithTtl(cacheKey, _searchTtl);
      if (stale != null) {
        try {
          final list = jsonDecode(stale.rawJson) as List<dynamic>;
          final matches = list
              .map((m) => QuranSearchMatch.fromJson(m as Map<String, dynamic>))
              .toList(growable: false);
          return Success(matches, fromCache: true);
        } catch (_) {}
      }
      return _mapDioFailure(e);
    } catch (e) {
      return Failure(e.toString(), cause: e);
    }
  }

  Future<void> _refreshPermanentObject(String url, String cacheKey) async {
    try {
      final data = await _fetchAlQuranData(url);
      if (data is Map<String, dynamic>) {
        await _cacheStore.putPermanent(cacheKey, jsonEncode(data));
      }
    } catch (_) {}
  }

  Future<dynamic> _fetchAlQuranData(String url) async {
    final response = await _dioClient.get(url);
    final json = response.data;
    if (json is! Map<String, dynamic>) {
      throw const FormatException('لم تصل بيانات صحيحة من الخدمة.');
    }
    if (json['code'] != 200 && json['status'] != 'OK') {
      throw FormatException(
        (json['status'] as String?) ?? 'لم تصل بيانات صحيحة من الخدمة.',
      );
    }
    return json['data'];
  }

  List<Surah> _parseSurahList(dynamic raw) {
    if (raw is! List) {
      throw const FormatException('قائمة السور غير مكتملة.');
    }
    return raw
        .map((e) => Surah.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Failure<T> _mapDioFailure<T>(DioException e) {
    final isOffline = e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout;
    final status = e.response?.statusCode;
    final message = isOffline
        ? 'تعذر الاتصال بالإنترنت؛ تحقق من الشبكة وحاول مرة أخرى.'
        : status != null
            ? 'تعذر الاتصال بالخدمة ($status).'
            : 'تعذر الاتصال بالخدمة.';
    return Failure(
      message,
      isOffline: isOffline,
      statusCode: status,
      cause: e,
    );
  }
}
