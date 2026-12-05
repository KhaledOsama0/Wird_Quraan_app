/// External API base URLs and static media endpoints from `reference_web/app.js`.
abstract final class ApiEndpoints {
  static const String alQuranBase = 'https://api.alquran.cloud/v1';
  static const String mp3QuranBase = 'https://mp3quran.net/api/v3';
  static const String mp3QuranWwwBase = 'https://www.mp3quran.net/api/v3';
  static const String alAdhanBase = 'https://api.aladhan.com/v1';

  // AlQuran Cloud
  static String surahList() => '$alQuranBase/surah';
  static String surah(int number, [String? edition]) => edition != null && edition.isNotEmpty
      ? '$alQuranBase/surah/$number/$edition'
      : '$alQuranBase/surah/$number';
  static String surahUthmani(int number) =>
      '$alQuranBase/surah/$number/quran-uthmani';
  static String mushafPage(int page) =>
      '$alQuranBase/page/$page/quran-uthmani';
  static String ayahTafsir(int surah, int ayah) =>
      '$alQuranBase/ayah/$surah:$ayah/ar.muyassar';
  static String searchQuran(String query) =>
      '$alQuranBase/search/${Uri.encodeComponent(query)}/all/ar';

  // MP3Quran
  static String timingReads() => '$mp3QuranBase/ayat_timing/reads';
  static String ayahTimings(int surah, int readId) =>
      '$mp3QuranBase/ayat_timing?surah=$surah&read=$readId';
  static String radiosAr() => '$mp3QuranWwwBase/radios?language=ar';

  // AlAdhan
  static String timingsByCity({
    required String dateDdMmYyyy,
    required String city,
    required String country,
    required int method,
  }) =>
      '$alAdhanBase/timingsByCity/$dateDdMmYyyy'
      '?city=${Uri.encodeComponent(city)}'
      '&country=${Uri.encodeComponent(country)}'
      '&method=$method';

  static String timingsByCoords({
    required String dateDdMmYyyy,
    required double latitude,
    required double longitude,
    required int method,
  }) =>
      '$alAdhanBase/timings/$dateDdMmYyyy'
      '?latitude=$latitude&longitude=$longitude&method=$method';

  static String qibla(double latitude, double longitude) =>
      '$alAdhanBase/qibla/$latitude/$longitude';
}
