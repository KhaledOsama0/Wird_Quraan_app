import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/cache_store.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../../../core/utils/result.dart';
import '../../domain/models/ayah_timing.dart';
import '../../domain/models/reciter.dart';
import '../../domain/repositories/timings_repository.dart';

/// Repository for MP3Quran ayah timing reads & per-surah timings with TTL cache.
class TimingsRepositoryImpl implements TimingsRepository {
  TimingsRepositoryImpl({
    required this.dioClient,
    required this.cacheStore,
  });

  final DioClient dioClient;
  final CacheStore cacheStore;

  DioClient get _dioClient => dioClient;
  CacheStore get _cacheStore => cacheStore;

  static const String _readsCacheKey = 'mp3quran:timing_reads';
  static const Duration _readsTtl = Duration(days: 7);
  static const Duration _timingsTtl = Duration(days: 30);

  @override
  Future<Result<List<TimingRead>>> getTimingReads() async {
    final cached = await _cacheStore.getWithTtl(_readsCacheKey, _readsTtl);
    if (cached != null && !cached.isExpired) {
      try {
        return Success(_parseReads(jsonDecode(cached.rawJson)), fromCache: true);
      } catch (_) {}
    }

    try {
      final response = await _dioClient.get(ApiEndpoints.timingReads());
      final reads = _parseReads(response.data);
      await _cacheStore.putWithTtl(
        _readsCacheKey,
        jsonEncode(reads.map((r) => r.toJson()).toList(growable: false)),
      );
      return Success(reads);
    } on DioException catch (e) {
      if (cached != null) {
        try {
          return Success(
            _parseReads(jsonDecode(cached.rawJson)),
            fromCache: true,
          );
        } catch (_) {}
      }
      return Failure(
        'تعذر جلب قائمة توقيتات القراء.',
        isOffline: e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout,
        statusCode: e.response?.statusCode,
        cause: e,
      );
    } catch (e) {
      return Failure(e.toString(), cause: e);
    }
  }

  @override
  Future<Result<SurahTimings?>> getSurahTimings(
    String reciterId,
    int surahNumber,
  ) async {
    final cacheKey = 'mp3quran:timings:$reciterId:$surahNumber';
    final cached = await _cacheStore.getWithTtl(cacheKey, _timingsTtl);
    if (cached != null && !cached.isExpired) {
      try {
        final decoded = jsonDecode(cached.rawJson);
        if (decoded == null) {
          return const Success(null, fromCache: true);
        }
        return Success(
          SurahTimings.fromJson(decoded as Map<String, dynamic>),
          fromCache: true,
        );
      } catch (_) {}
    }

    final readsResult = await getTimingReads();
    if (readsResult case Failure<List<TimingRead>> f) {
      if (cached != null) {
        try {
          final decoded = jsonDecode(cached.rawJson);
          if (decoded == null) return const Success(null, fromCache: true);
          return Success(
            SurahTimings.fromJson(decoded as Map<String, dynamic>),
            fromCache: true,
          );
        } catch (_) {}
      }
      return Failure(
        f.message,
        isOffline: f.isOffline,
        statusCode: f.statusCode,
        cause: f.cause,
      );
    }

    final reads = (readsResult as Success<List<TimingRead>>).data;
    final reciter = Reciter.byId(reciterId);
    final match = _findMatchingRead(reads, reciter);

    if (match == null) {
      await _cacheStore.putWithTtl(cacheKey, 'null');
      return const Success(null);
    }

    try {
      final response = await _dioClient.get(
        ApiEndpoints.ayahTimings(surahNumber, match.id),
      );
      final rows = _extractTimingRows(response.data)
          .map((e) => AyahTiming.fromApiJson(e as Map<String, dynamic>))
          .where((r) => r.isValid)
          .toList()
        ..sort((a, b) => a.startSeconds.compareTo(b.startSeconds));

      if (rows.isEmpty) {
        await _cacheStore.putWithTtl(cacheKey, 'null');
        return const Success(null);
      }

      final timings = SurahTimings(
        readId: match.id,
        surahNumber: surahNumber,
        reciterId: reciterId,
        rows: rows,
      );
      await _cacheStore.putWithTtl(cacheKey, jsonEncode(timings.toJson()));
      return Success(timings);
    } on DioException catch (e) {
      if (cached != null) {
        try {
          final decoded = jsonDecode(cached.rawJson);
          if (decoded == null) return const Success(null, fromCache: true);
          return Success(
            SurahTimings.fromJson(decoded as Map<String, dynamic>),
            fromCache: true,
          );
        } catch (_) {}
      }
      return Failure(
        'تعذر جلب توقيتات الآيات.',
        isOffline: e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout,
        statusCode: e.response?.statusCode,
        cause: e,
      );
    } catch (e) {
      return Failure(e.toString(), cause: e);
    }
  }

  List<TimingRead> _parseReads(dynamic payload) {
    final List<dynamic> list;
    if (payload is List<dynamic>) {
      list = payload;
    } else if (payload is Map<String, dynamic>) {
      list = (payload['reads'] as List<dynamic>?) ??
          (payload['data'] as List<dynamic>?) ??
          const [];
    } else {
      list = const [];
    }
    return list
        .map((e) => TimingRead.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  List<dynamic> _extractTimingRows(dynamic payload) {
    if (payload is List<dynamic>) return payload;
    if (payload is Map<String, dynamic>) {
      return (payload['data'] as List<dynamic>?) ??
          (payload['ayat_timing'] as List<dynamic>?) ??
          const [];
    }
    return const [];
  }

  TimingRead? _findMatchingRead(List<TimingRead> reads, Reciter reciter) {
    final reciterFolder = TimingRead.normalizeFolderUrl(reciter.baseUrl);
    for (final read in reads) {
      if (read.normalizedFolder == reciterFolder) {
        return read;
      }
    }

    final targetName = _compactArabicName(reciter.name);
    final nameMatches = reads.where((read) {
      final candidate = _compactArabicName(read.name);
      return candidate == targetName ||
          (targetName.length >= 6 && candidate.contains(targetName)) ||
          (candidate.length >= 6 && targetName.contains(candidate));
    }).toList(growable: false);

    if (nameMatches.isEmpty) return null;
    for (final read in nameMatches) {
      if ((read.rewaya ?? '').contains('حفص')) {
        return read;
      }
    }
    return nameMatches.first;
  }

  String _compactArabicName(String name) {
    return ArabicTextUtils.normalize(name)
        .replaceAll('بن علي', '')
        .replaceAll(' ', '');
  }
}
