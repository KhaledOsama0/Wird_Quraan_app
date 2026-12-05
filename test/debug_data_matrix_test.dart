import 'package:flutter_test/flutter_test.dart';

import 'package:quran/core/data/static_data_loader.dart';
import 'package:quran/core/storage/cache_store.dart';
import 'package:quran/core/utils/result.dart';
import 'package:quran/features/debug_data/presentation/cubit/debug_data_cubit.dart';
import 'package:quran/features/debug_data/presentation/debug_data_screen.dart';
import 'package:quran/features/quran/domain/models/ayah.dart';
import 'package:quran/features/quran/domain/models/ayah_timing.dart';
import 'package:quran/features/quran/domain/models/mushaf_page.dart';
import 'package:quran/features/quran/domain/models/surah.dart';
import 'package:quran/features/quran/domain/repositories/quran_repository.dart';
import 'package:quran/features/quran/domain/repositories/tafsir_repository.dart';
import 'package:quran/features/quran/domain/repositories/timings_repository.dart';

import 'helpers/responsive_test_matrix.dart';

class _StubQuranRepo implements QuranRepository {
  @override
  Future<Result<MushafPage>> getMushafPage(int pageNumber) async =>
      const Success(
        MushafPage(
          pageNumber: 1,
          ayahs: [
            Ayah(
              number: 1,
              numberInSurah: 1,
              text: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
              juz: 1,
              page: 1,
            ),
          ],
        ),
        fromCache: true,
      );

  @override
  Future<Result<SurahDetail>> getSurah(int surahNumber, {String? edition}) async =>
      const Success(
        SurahDetail(
          surah: Surah(
            number: 1,
            name: 'سورة الفاتحة',
            englishName: 'Al-Faatiha',
            englishNameTranslation: 'The Opening',
            numberOfAyahs: 7,
            revelationType: 'Meccan',
          ),
          ayahs: [
            Ayah(
              number: 1,
              numberInSurah: 1,
              text: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
              juz: 1,
              page: 1,
            ),
          ],
        ),
        fromCache: true,
      );

  @override
  Future<Result<List<Surah>>> getSurahList() async => const Success([], fromCache: true);

  @override
  Future<Result<List<QuranSearchMatch>>> searchQuran(String query) async =>
      const Success([]);
}

class _StubTafsirRepo implements TafsirRepository {
  @override
  Future<Result<TafsirEntry>> getAyahTafsir(int s, int a) async =>
      const Success(
        TafsirEntry(surahNumber: 1, ayahNumber: 1, text: 'تفسير تجريبي'),
        fromCache: true,
      );
}

class _StubTimingsRepo implements TimingsRepository {
  @override
  Future<Result<SurahTimings?>> getSurahTimings(String r, int s) async =>
      const Success(
        SurahTimings(
          readId: 1,
          surahNumber: 1,
          reciterId: 'afs',
          rows: [AyahTiming(ayah: 1, startSeconds: 0, endSeconds: 5)],
        ),
        fromCache: true,
      );

  @override
  Future<Result<List<TimingRead>>> getTimingReads() async => const Success([]);
}

class _StubCache implements CacheStore {
  @override
  Future<void> clearAll() async {}
  @override
  Future<String?> getPermanent(String key) async => null;
  @override
  Future<CachedPayload?> getStale(String key) async => null;
  @override
  Future<CachedPayload?> getWithTtl(String key, Duration ttl) async => null;
  @override
  Future<int> permanentEntryCount() async => 4;
  @override
  Future<void> putPermanent(String key, String rawJson) async {}
  @override
  Future<void> putWithTtl(String key, String rawJson) async {}
  @override
  Future<int> ttlEntryCount() async => 2;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('DebugDataScreen passes full responsive matrix in loaded state',
      (tester) async {
    await expectNoOverflowAcrossMatrix(
      tester,
      buildWidget: (themeMode) {
        final cubit = DebugDataCubit(
          quranRepository: _StubQuranRepo(),
          tafsirRepository: _StubTafsirRepo(),
          timingsRepository: _StubTimingsRepo(),
          staticDataLoader: StaticDataLoader(),
          cacheStore: _StubCache(),
        )..runChecks();
        return wrapWithWardTheme(
          themeMode: themeMode,
          child: DebugDataScreen(cubit: cubit),
        );
      },
    );
  });
}
