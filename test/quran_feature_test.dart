import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran/core/constants/app_strings.dart';
import 'package:quran/core/router/app_routes.dart';
import 'package:quran/core/storage/prefs_models.dart';
import 'package:quran/core/storage/prefs_service.dart';
import 'package:quran/core/utils/result.dart';
import 'package:quran/features/quran/domain/models/ayah.dart';
import 'package:quran/features/quran/presentation/cubit/quran_reader_cubit.dart';
import 'package:quran/features/quran/presentation/cubit/quran_reader_state.dart';
import 'package:quran/features/quran/presentation/cubit/quran_search_cubit.dart';
import 'package:quran/features/quran/presentation/cubit/saved_ayahs_cubit.dart';
import 'package:quran/features/quran/presentation/cubit/surah_index_cubit.dart';
import 'package:quran/features/quran/presentation/cubit/surah_index_state.dart';
import 'package:quran/features/quran/presentation/screens/quran_reader_screen.dart';
import 'package:quran/features/quran/presentation/screens/quran_search_screen.dart';
import 'package:quran/features/quran/presentation/widgets/surah_index_pane.dart';

import 'helpers/responsive_test_matrix.dart';

class _FailingTranslationRepo extends TestFakeQuranRepository {
  @override
  Future<Result<SurahDetail>> getSurah(
    int surahNumber, {
    String? edition,
  }) async {
    if (edition != null && edition.isNotEmpty) {
      return const Failure('translation error');
    }
    return super.getSurah(surahNumber);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SurahIndexCubit', () {
    test('loads 114 surahs, searches normalized Arabic, filters and toggles favorites',
        () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final prefs = PrefsService(sp);
      final cubit = SurahIndexCubit(
        quranRepository: TestFakeQuranRepository(),
        prefsService: prefs,
      );

      await cubit.load();
      expect(cubit.state, isA<SurahIndexLoaded>());
      var loaded = cubit.state as SurahIndexLoaded;
      expect(loaded.allSurahs.length, 114);

      cubit.setSearchQuery('البقره');
      loaded = cubit.state as SurahIndexLoaded;
      expect(loaded.filteredSurahs.length, 1);
      expect(loaded.filteredSurahs.first.number, 2);

      cubit.setSearchQuery('');
      cubit.setFilter(SurahFilter.medinan);
      loaded = cubit.state as SurahIndexLoaded;
      expect(loaded.filteredSurahs.every((s) => !s.isMeccan), isTrue);

      final added = await cubit.toggleFavorite(2);
      expect(added, isTrue);
      cubit.setFilter(SurahFilter.favorites);
      loaded = cubit.state as SurahIndexLoaded;
      expect(loaded.filteredSurahs.map((s) => s.number), [2]);

      await cubit.close();
    });
  });

  group('QuranReaderCubit', () {
    test('handles Bismillah, auto last-read, copy/share formatting, and translation fallback',
        () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final prefs = PrefsService(sp);
      await prefs.setTranslation('en.sahih');

      final cubit = QuranReaderCubit(
        quranRepository: _FailingTranslationRepo(),
        prefsService: prefs,
      );

      await cubit.loadSurah(2);
      final loaded = cubit.state as QuranReaderLoaded;
      expect(loaded.showBismillah, isTrue);
      expect(loaded.translationWarning, AppStrings.translationLoadFailed);
      expect(prefs.getLastRead()?.surah, 2);

      await cubit.selectAyah(3);
      expect((cubit.state as QuranReaderLoaded).selectedAyahNumber, 3);
      expect(prefs.getLastRead()?.ayah, 3);

      final item = (cubit.state as QuranReaderLoaded).selectedItem!;
      expect(cubit.buildShareAyahText(item), contains('سُورَةُ البَقَرَةِ'));
      expect(cubit.buildCopySurahText(), contains('سُورَةُ البَقَرَةِ'));

      final bookmarkMsg = await cubit.saveBookmarkForSelected();
      expect(bookmarkMsg, contains('الآية ٣'));
      expect(prefs.getBookmark()?.ayah, 3);

      await cubit.close();
    });
  });

  group('SavedAyahsCubit & QuranSearchCubit', () {
    test('toggles saved ayahs and validates search length', () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final prefs = PrefsService(sp);
      final savedCubit = SavedAyahsCubit(prefsService: prefs);

      const ayah = SavedAyah(
        key: '2:255',
        surah: 2,
        ayah: 255,
        surahName: 'سُورَةُ البَقَرَةِ',
        text: 'آية الكرسي',
      );
      expect(await savedCubit.toggle(ayah), isTrue);
      expect(savedCubit.state.ayahs.length, 1);
      await savedCubit.remove('2:255');
      expect(savedCubit.state.ayahs, isEmpty);

      final searchCubit = QuranSearchCubit(
        quranRepository: TestFakeQuranRepository(),
      );
      await searchCubit.search('أ');
      expect(searchCubit.state, isA<QuranSearchTooShort>());
      await searchCubit.search('الصابرين');
      expect(searchCubit.state, isA<QuranSearchLoaded>());
      expect((searchCubit.state as QuranSearchLoaded).matches.length, 1);

      await savedCubit.close();
      await searchCubit.close();
    });
  });

  group('Quran responsive matrix tests', () {
    testWidgets('QuranTabScreen (compact list & expanded master-detail) passes matrix',
        (tester) async {
      await expectRouteCleanAcrossMatrix(tester, initialRoute: AppRoutes.quran);
    });

    testWidgets('QuranReaderScreen (with selected ayah action bar) passes matrix',
        (tester) async {
      await registerTestServiceLocator();
      await expectNoOverflowAcrossMatrix(
        tester,
        buildWidget: (themeMode) => wrapWithWardTheme(
          themeMode: themeMode,
          child: const QuranReaderScreen(surahNumber: 2, targetAyah: 1),
        ),
      );
    });

    testWidgets('QuranSearchScreen passes matrix with highlighted results',
        (tester) async {
      await registerTestServiceLocator();
      await expectNoOverflowAcrossMatrix(
        tester,
        buildWidget: (themeMode) {
          final cubit = QuranSearchCubit(
            quranRepository: TestFakeQuranRepository(),
          )..search('الصابرين');
          return wrapWithWardTheme(
            themeMode: themeMode,
            child: QuranSearchScreen(cubit: cubit),
          );
        },
      );
    });

    testWidgets('SavedAyahsScreen passes matrix with saved item',
        (tester) async {
      await expectRouteCleanAcrossMatrix(
        tester,
        initialRoute: AppRoutes.saved,
        seedPrefs: (prefs) => prefs.setSavedAyahs(const [
          SavedAyah(
            key: '2:255',
            surah: 2,
            ayah: 255,
            surahName: 'سُورَةُ البَقَرَةِ',
            text: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ',
          ),
        ]),
      );
    });

    testWidgets('SurahIndexPane adapts between compact and expanded',
        (tester) async {
      await registerTestServiceLocator();
      await expectNoOverflowAcrossMatrix(
        tester,
        buildWidget: (themeMode) => wrapWithWardTheme(
          themeMode: themeMode,
          child: Scaffold(
            body: SurahIndexPane(
              onOpenSurah: (_, {int? targetAyah}) {},
              onOpenSearch: () {},
            ),
          ),
        ),
      );
    });
  });
}
