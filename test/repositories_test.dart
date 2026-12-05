import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quran/core/network/dio_client.dart';
import 'package:quran/core/storage/cache_store.dart';
import 'package:quran/core/utils/result.dart';
import 'package:quran/features/prayer/data/repositories/prayer_repository_impl.dart';
import 'package:quran/features/prayer/domain/models/prayer_day.dart';
import 'package:quran/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:quran/features/quran/data/repositories/tafsir_repository_impl.dart';
import 'package:quran/features/quran/data/repositories/timings_repository_impl.dart';
import 'package:quran/features/quran/domain/models/ayah.dart';
import 'package:quran/features/quran/domain/models/ayah_timing.dart';
import 'package:quran/features/quran/domain/models/mushaf_page.dart';
import 'package:quran/features/quran/domain/models/surah.dart';

typedef MockHandler = Future<ResponseBody> Function(RequestOptions options);

class _MockAdapter implements HttpClientAdapter {
  _MockAdapter(this.handler);

  MockHandler handler;
  final List<String> requestedUrls = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requestedUrls.add(options.uri.toString());
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

class _MemoryCacheStore implements CacheStore {
  final Map<String, String> _perm = {};
  final Map<String, CachedPayload> _ttl = {};

  @override
  Future<void> clearAll() async {
    _perm.clear();
    _ttl.clear();
  }

  @override
  Future<String?> getPermanent(String key) async => _perm[key];

  @override
  Future<CachedPayload?> getStale(String key) async => _ttl[key];

  @override
  Future<CachedPayload?> getWithTtl(String key, Duration ttl) async {
    final entry = _ttl[key];
    if (entry == null) return null;
    final expired = DateTime.now().difference(entry.cachedAt) > ttl;
    return CachedPayload(
      rawJson: entry.rawJson,
      cachedAt: entry.cachedAt,
      isExpired: expired,
    );
  }

  @override
  Future<int> permanentEntryCount() async => _perm.length;

  @override
  Future<void> putPermanent(String key, String rawJson) async {
    _perm[key] = rawJson;
  }

  @override
  Future<void> putWithTtl(String key, String rawJson) async {
    _ttl[key] = CachedPayload(
      rawJson: rawJson,
      cachedAt: DateTime.now(),
      isExpired: false,
    );
  }

  @override
  Future<int> ttlEntryCount() async => _ttl.length;
}

ResponseBody _jsonResponse(Object data, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: ['application/json; charset=utf-8'],
    },
  );
}

void main() {
  group('DioClient retry behavior', () {
    test('retries transient 503 and succeeds', () async {
      var calls = 0;
      final dio = Dio();
      dio.httpClientAdapter = _MockAdapter((_) async {
        calls++;
        if (calls == 1) {
          return _jsonResponse({'error': 'busy'}, statusCode: 503);
        }
        return _jsonResponse({'ok': true});
      });

      final client = DioClient(
        dio: dio,
        maxRetries: 2,
        retryDelays: const [Duration.zero, Duration.zero],
      );
      final res = await client.get('https://example.test/ping');
      expect(calls, 2);
      expect(res.data, {'ok': true});
    });
  });

  group('QuranRepositoryImpl', () {
    test('fetches 114 surahs, surah text, mushaf page, and serves offline cache',
        () async {
      final cache = _MemoryCacheStore();
      final dio = Dio();
      final adapter = _MockAdapter((options) async {
        final path = options.uri.path;
        if (path.endsWith('/surah')) {
          return _jsonResponse({
            'code': 200,
            'status': 'OK',
            'data': List.generate(
              114,
              (i) => {
                'number': i + 1,
                'name': 'سورة ${i + 1}',
                'englishName': 'Surah ${i + 1}',
                'englishNameTranslation': 'Surah ${i + 1}',
                'numberOfAyahs': 7,
                'revelationType': 'Meccan',
              },
            ),
          });
        }
        if (path.endsWith('/surah/1')) {
          return _jsonResponse({
            'code': 200,
            'status': 'OK',
            'data': {
              'number': 1,
              'name': 'سُورَةُ ٱلْفَاتِحَةِ',
              'englishName': 'Al-Faatiha',
              'englishNameTranslation': 'The Opening',
              'numberOfAyahs': 7,
              'revelationType': 'Meccan',
              'ayahs': [
                {
                  'number': 1,
                  'numberInSurah': 1,
                  'text': 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                  'juz': 1,
                  'page': 1,
                },
              ],
            },
          });
        }
        if (path.endsWith('/page/1/quran-uthmani')) {
          return _jsonResponse({
            'code': 200,
            'status': 'OK',
            'data': {
              'number': 1,
              'ayahs': [
                {
                  'number': 1,
                  'numberInSurah': 1,
                  'text': 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                  'juz': 1,
                  'page': 1,
                  'surah': {'number': 1, 'name': 'سُورَةُ ٱلْفَاتِحَةِ'},
                },
              ],
            },
          });
        }
        if (path.contains('/search/')) {
          return _jsonResponse({'status': 'Not Found'}, statusCode: 404);
        }
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      });
      dio.httpClientAdapter = adapter;

      final repo = QuranRepositoryImpl(
        dioClient: DioClient(
          dio: dio,
          retryDelays: const [Duration.zero, Duration.zero],
        ),
        cacheStore: cache,
        enableBackgroundRefresh: false,
      );

      final surahsOnline = await repo.getSurahList();
      expect(surahsOnline, isA<Success<List<Surah>>>());
      expect((surahsOnline as Success<List<Surah>>).data.length, 114);
      expect(surahsOnline.fromCache, isFalse);

      final surahOnline = await repo.getSurah(1);
      expect(surahOnline, isA<Success<SurahDetail>>());

      final pageOnline = await repo.getMushafPage(1);
      expect(pageOnline, isA<Success<MushafPage>>());

      final search404 = await repo.searchQuran('كلمةغيرموجودة');
      expect(search404, isA<Success<List<QuranSearchMatch>>>());
      expect((search404 as Success<List<QuranSearchMatch>>).data, isEmpty);

      // Simulate airplane mode
      adapter.handler = (options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      };

      final surahsOffline = await repo.getSurahList();
      expect(surahsOffline, isA<Success<List<Surah>>>());
      expect((surahsOffline as Success<List<Surah>>).fromCache, isTrue);

      final surahOffline = await repo.getSurah(1);
      expect((surahOffline as Success<SurahDetail>).fromCache, isTrue);

      final pageOffline = await repo.getMushafPage(1);
      expect((pageOffline as Success<MushafPage>).fromCache, isTrue);
    });
  });

  group('TafsirRepositoryImpl & TimingsRepositoryImpl', () {
    test('caches tafsir permanently and ayah timings with TTL', () async {
      final cache = _MemoryCacheStore();
      final dio = Dio();
      final adapter = _MockAdapter((options) async {
        final uri = options.uri.toString();
        if (uri.contains('/ayah/1:1/ar.muyassar')) {
          return _jsonResponse({
            'code': 200,
            'status': 'OK',
            'data': {
              'numberInSurah': 1,
              'text': 'أبتدئ قراءة القرآن باسم الله مستعينا به',
              'surah': {'number': 1, 'name': 'سُورَةُ ٱلْفَاتِحَةِ'},
              'edition': {'identifier': 'ar.muyassar'},
            },
          });
        }
        if (uri.contains('/ayat_timing/reads')) {
          return _jsonResponse([
            {
              'id': 123,
              'name': 'مشاري العفاسي',
              'rewaya': 'حفص عن عاصم',
              'folder_url': 'https://cdn.mp3quran.net/audio/mishary-alafasy/r1/',
            },
          ]);
        }
        if (uri.contains('/ayat_timing?surah=1&read=123')) {
          return _jsonResponse([
            {'ayah': 2, 'start_time': 6000, 'end_time': 10000},
            {'ayah': 1, 'start_time': 0, 'end_time': 5500},
            {'ayah': 0, 'start_time': 0, 'end_time': 100},
          ]);
        }
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      });
      dio.httpClientAdapter = adapter;
      final client = DioClient(
        dio: dio,
        retryDelays: const [Duration.zero, Duration.zero],
      );

      final tafsirRepo = TafsirRepositoryImpl(
        dioClient: client,
        cacheStore: cache,
        enableBackgroundRefresh: false,
      );
      final timingsRepo = TimingsRepositoryImpl(
        dioClient: client,
        cacheStore: cache,
      );

      final tafsirRes = await tafsirRepo.getAyahTafsir(1, 1);
      expect((tafsirRes as Success<TafsirEntry>).fromCache, isFalse);

      final timingsRes = await timingsRepo.getSurahTimings('afs', 1);
      final timings = (timingsRes as Success<SurahTimings?>).data!;
      expect(timings.rows.length, 2);
      expect(timings.rows.first.ayah, 1);
      expect(timings.rows.first.endSeconds, 5.5);
      expect(timings.rowAt(7.0)?.ayah, 2);

      // Simulate offline mode
      adapter.handler = (options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      };

      expect(
        ((await tafsirRepo.getAyahTafsir(1, 1)) as Success<TafsirEntry>)
            .fromCache,
        isTrue,
      );
      expect(
        ((await timingsRepo.getSurahTimings('afs', 1))
                as Success<SurahTimings?>)
            .fromCache,
        isTrue,
      );
    });
  });

  group('PrayerRepositoryImpl & HiveCacheStore', () {
    test('fetches timings + qibla and persists in real HiveCacheStore',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('ward_hive_test_');
      final cache = await HiveCacheStore.init(directoryPath: tempDir.path);
      addTearDown(() async {
        await cache.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });
      final dio = Dio();
      final adapter = _MockAdapter((options) async {
        final uri = options.uri.toString();
        if (uri.contains('/timingsByCity/')) {
          return _jsonResponse({
            'code': 200,
            'status': 'OK',
            'data': {
              'timings': {
                'Fajr': '04:10',
                'Sunrise': '05:40',
                'Dhuhr': '12:00',
                'Asr': '15:30',
                'Maghrib': '18:20',
                'Isha': '19:45',
              },
              'date': {
                'readable': '07 May 2026',
                'hijri': {'date': '20-11-1447'},
              },
              'meta': {
                'latitude': 31.04,
                'longitude': 31.37,
                'method': {'name': 'Egyptian General Authority of Survey'},
              },
            },
          });
        }
        if (uri.contains('/qibla/')) {
          return _jsonResponse({
            'code': 200,
            'status': 'OK',
            'data': {
              'latitude': 31.04,
              'longitude': 31.37,
              'direction': 137.4,
            },
          });
        }
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      });
      dio.httpClientAdapter = adapter;

      final repo = PrayerRepositoryImpl(
        dioClient: DioClient(
          dio: dio,
          retryDelays: const [Duration.zero, Duration.zero],
        ),
        cacheStore: cache,
      );

      final dayRes = await repo.getTimingsByCity(
        city: 'المنصورة',
        country: 'مصر',
        method: 5,
        date: DateTime(2026, 5, 7),
      );
      expect(dayRes, isA<Success<PrayerDay>>());
      expect((dayRes as Success<PrayerDay>).data.timeFor('Fajr'), '04:10');

      final qiblaRes = await repo.getQibla(latitude: 31.04, longitude: 31.37);
      expect((qiblaRes as Success<QiblaDirection>).data.direction, 137.4);

      // Offline hit from Hive TTL box
      adapter.handler = (options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      };

      final dayOffline = await repo.getTimingsByCity(
        city: 'المنصورة',
        country: 'مصر',
        method: 5,
        date: DateTime(2026, 5, 7),
      );
      expect((dayOffline as Success<PrayerDay>).fromCache, isTrue);
    });
  });
}
