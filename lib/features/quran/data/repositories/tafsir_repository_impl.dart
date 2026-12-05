import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/cache_store.dart';
import '../../../../core/utils/result.dart';
import '../../domain/models/mushaf_page.dart';
import '../../domain/repositories/tafsir_repository.dart';

/// Repository for `ar.muyassar` ayah tafsir with permanent cache-first +
/// background refresh mirroring `sw.js`.
class TafsirRepositoryImpl implements TafsirRepository {
  TafsirRepositoryImpl({
    required this.dioClient,
    required this.cacheStore,
    this.enableBackgroundRefresh = true,
  });

  final DioClient dioClient;
  final CacheStore cacheStore;
  final bool enableBackgroundRefresh;

  DioClient get _dioClient => dioClient;
  CacheStore get _cacheStore => cacheStore;

  @override
  Future<Result<TafsirEntry>> getAyahTafsir(
    int surahNumber,
    int ayahNumber,
  ) async {
    final cacheKey = 'alquran:tafsir:$surahNumber:$ayahNumber:ar.muyassar';
    final url = ApiEndpoints.ayahTafsir(surahNumber, ayahNumber);

    final cachedRaw = await _cacheStore.getPermanent(cacheKey);
    if (cachedRaw != null) {
      try {
        final entry =
            TafsirEntry.fromJson(jsonDecode(cachedRaw) as Map<String, dynamic>);
        if (enableBackgroundRefresh) {
          unawaited(_refreshTafsir(url, cacheKey));
        }
        return Success(entry, fromCache: true);
      } catch (_) {}
    }

    try {
      final data = await _fetchData(url);
      final entry = TafsirEntry.fromJson(data);
      await _cacheStore.putPermanent(cacheKey, jsonEncode(data));
      return Success(entry);
    } on DioException catch (e) {
      final isOffline = e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout;
      return Failure(
        'تعذر تحميل التفسير حاليًا. يمكنك قراءة الآية ومراجعة تفسير موثوق من مصدر آخر.',
        isOffline: isOffline,
        statusCode: e.response?.statusCode,
        cause: e,
      );
    } catch (e) {
      return Failure(e.toString(), cause: e);
    }
  }

  Future<void> _refreshTafsir(String url, String cacheKey) async {
    try {
      final data = await _fetchData(url);
      await _cacheStore.putPermanent(cacheKey, jsonEncode(data));
    } catch (_) {}
  }

  Future<Map<String, dynamic>> _fetchData(String url) async {
    final response = await _dioClient.get(url);
    final json = response.data;
    if (json is! Map<String, dynamic> ||
        (json['code'] != 200 && json['status'] != 'OK') ||
        json['data'] is! Map<String, dynamic>) {
      throw const FormatException('لم يتوفر نص التفسير لهذه الآية.');
    }
    return json['data'] as Map<String, dynamic>;
  }
}
