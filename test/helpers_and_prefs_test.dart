import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran/core/constants/storage_keys.dart';
import 'package:quran/core/data/static_data_loader.dart';
import 'package:quran/core/storage/prefs_models.dart';
import 'package:quran/core/storage/prefs_service.dart';
import 'package:quran/core/utils/arabic_numbers.dart';
import 'package:quran/core/utils/arabic_text_utils.dart';
import 'package:quran/features/prayer/domain/models/prayer_day.dart';
import 'package:quran/features/quran/domain/models/reciter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ArabicTextUtils & arNum', () {
    test('arNum converts ASCII digits to Arabic-Indic', () {
      expect(arNum(0), '٠');
      expect(arNum('1234567890'), '١٢٣٤٥٦٧٨٩٠');
      expect(arNum('آية 255'), 'آية ٢٥٥');
    });

    test('normalize removes diacritics, normalizes alef/ta/ya and digits', () {
      expect(
        ArabicTextUtils.normalize('إِيمَانٌ وَهُدًى — ٢٥٥'),
        'ايمان وهدي — 255',
      );
      expect(ArabicTextUtils.normalize('الْحَمْدُ لِلَّهِ'), 'الحمد لله');
      expect(ArabicTextUtils.normalize('رحمـة'), 'رحمه');
    });

    test('stripLeadingBismillah strips only ayah 1 of surahs other than 1 and 9',
        () {
      const ayah1WithBismillah =
          'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ الٓمٓ';
      const uthmaniAyah1WithBismillah =
          'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَـٰنِ ٱلرَّحِیمِ الۤمۤ';
      expect(
        ArabicTextUtils.stripLeadingBismillah(ayah1WithBismillah, 2, 1),
        'الٓمٓ',
      );
      expect(
        ArabicTextUtils.stripLeadingBismillah(uthmaniAyah1WithBismillah, 2, 1),
        'الۤمۤ',
      );
      expect(
        ArabicTextUtils.stripLeadingBismillah(ayah1WithBismillah, 1, 1),
        ayah1WithBismillah,
      );
      expect(
        ArabicTextUtils.stripLeadingBismillah(ayah1WithBismillah, 9, 1),
        ayah1WithBismillah,
      );
      expect(
        ArabicTextUtils.stripLeadingBismillah(ayah1WithBismillah, 2, 2),
        ayah1WithBismillah,
      );
    });

    test('timeText and durationText format seconds cleanly', () {
      expect(ArabicTextUtils.timeText(null), '٠:٠٠');
      expect(ArabicTextUtils.timeText(-5), '٠:٠٠');
      expect(ArabicTextUtils.timeText(65), '١:٠٥');
      expect(ArabicTextUtils.timeText(3661), '١:٠١:٠١');
      expect(ArabicTextUtils.durationText(0), 'غير متاحة');
      expect(ArabicTextUtils.durationText(8 * 3600 + 1), 'غير متاحة');
      expect(ArabicTextUtils.durationText(125), '٢:٠٥');
    });

    test('localDate, alAdhanDate, cleanTime, and formatTime12Ar match web app',
        () {
      final dt = DateTime(2026, 5, 7);
      expect(ArabicTextUtils.localDate(dt), '2026-05-07');
      expect(ArabicTextUtils.alAdhanDate(dt), '07-05-2026');
      expect(ArabicTextUtils.cleanTime('04:15 (EET)'), '04:15');
      expect(ArabicTextUtils.formatTime12Ar('00:05 (EET)'), '١٢:٠٥ ص');
      expect(ArabicTextUtils.formatTime12Ar('15:30'), '٣:٣٠ م');
    });
  });

  group('Reciter & AdhanVoice catalogs', () {
    test('contains all 10 reciters and 4 adhan voices from app.js', () {
      expect(Reciter.all.length, 10);
      expect(Reciter.byId('afs').name, 'مشاري العفاسي');
      expect(
        Reciter.byId('afs').surahAudioUrl(1),
        'https://server8.mp3quran.net/afs/001.mp3',
      );
      expect(AdhanVoice.all.length, 4);
      expect(
        AdhanVoice.byId('a9').url,
        'https://cdn.aladhan.com/audio/adhans/a9.mp3',
      );
    });
  });

  group('PrefsService', () {
    test('persists all KEYS with web-compatible JSON shapes', () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final prefs = PrefsService(sp);

      await prefs.setFavorites([1, 18, 114]);
      expect(jsonDecode(sp.getString(StorageKeys.favorites)!), [1, 18, 114]);
      expect(prefs.getFavorites(), [1, 18, 114]);

      const lastRead = LastReadPosition(surah: 18, ayah: 10, page: 294);
      await prefs.setLastRead(lastRead);
      expect(prefs.getLastRead(), lastRead);

      const bookmark = ReadingBookmark(surah: 2, ayah: 255, page: 42);
      await prefs.setBookmark(bookmark);
      expect(prefs.getBookmark(), bookmark);

      const savedAyah = SavedAyah(
        key: '2:255',
        surah: 2,
        ayah: 255,
        surahName: 'سورة البقرة',
        text: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ',
      );
      await prefs.setSavedAyahs([savedAyah]);
      expect(prefs.getSavedAyahs(), [savedAyah]);

      await prefs.setTasbeehCount(99);
      await prefs.setTasbeehTarget(100);
      expect(prefs.getTasbeehCount(), 99);
      expect(prefs.getTasbeehTarget(), 100);

      const adhkar = AdhkarProgress(
        date: '2026-05-07',
        counts: {'m-ikhlas': 3},
      );
      await prefs.setAdhkarProgress(adhkar);
      expect(prefs.getAdhkarProgress(), adhkar);

      const khatma = KhatmaProgress(
        days: 30,
        pages: 120,
        daily: 20,
        date: '2026-05-07',
      );
      await prefs.setKhatmaProgress(khatma);
      expect(prefs.getKhatmaProgress(), khatma);

      const city = SavedCity(city: 'القاهرة', country: 'مصر');
      await prefs.setCity(city);
      expect(prefs.getCity(), city);

      await prefs.setPrayerMethod(4);
      await prefs.setPrayerNotify(true);
      await prefs.setPrayerLeadMinutes(10);
      await prefs.setAdhanSoundEnabled(false);
      await prefs.setAdhanVoice('a4');
      expect(prefs.getPrayerMethod(), 4);
      expect(prefs.getPrayerNotify(), isTrue);
      expect(prefs.getPrayerLeadMinutes(), 10);
      expect(prefs.getAdhanSoundEnabled(), isFalse);
      expect(prefs.getAdhanVoice(), 'a4');

      const fired = PrayerAlertsFired(
        date: '2026-05-07',
        keys: {'Fajr_exact': true},
      );
      await prefs.setPrayerAlertsFired(fired);
      expect(prefs.getPrayerAlertsFired(), fired);

      await prefs.setReciter('husary');
      await prefs.setTranslation('en.sahih');
      await prefs.setShowTafsir(true);
      expect(prefs.getReciter(), 'husary');
      expect(prefs.getTranslation(), 'en.sahih');
      expect(prefs.getShowTafsir(), isTrue);
    });
  });

  group('StaticDataLoader', () {
    test('loads extracted asset JSON files matching source counts verbatim',
        () async {
      final loader = StaticDataLoader();
      final dailyVerses = await loader.loadDailyVerses();
      final adhkar = await loader.loadAdhkar();
      final duas = await loader.loadDuas();
      final seerah = await loader.loadSeerah();
      final podcasts = await loader.loadPodcasts();

      expect(dailyVerses.length, 7);
      expect(adhkar.length, 17);
      final totalAdhkar =
          adhkar.values.fold<int>(0, (sum, list) => sum + list.length);
      expect(totalAdhkar, 106);
      expect(duas.categories.length, 6);
      expect(duas.items.length, 18);
      expect(seerah.eras.length, 3);
      expect(seerah.events.length, 10);
      expect(podcasts.length, 4);
    });
  });
}
