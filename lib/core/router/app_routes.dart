/// Centralized route paths for Ward (وِرد).
abstract final class AppRoutes {
  static const String home = '/';
  static const String quran = '/quran';
  static const String quranSearch = '/quran/search';
  static const String quranReader = '/quran/reader/:surah';
  static String quranReaderLocation(int surah, {int? ayah}) => ayah != null
      ? '/quran/reader/$surah?ayah=$ayah'
      : '/quran/reader/$surah';
  static const String azkar = '/azkar';
  static const String prayer = '/prayer';
  static const String more = '/more';

  // Secondary destinations listed in "المزيد"
  static const String mushaf = '/more/mushaf';
  static String mushafLocation({int? page, int? surah, int? ayah}) {
    final params = <String, String>{};
    if (page != null) params['page'] = '$page';
    if (surah != null) params['surah'] = '$surah';
    if (ayah != null) params['ayah'] = '$ayah';
    if (params.isEmpty) return mushaf;
    return Uri(path: mushaf, queryParameters: params).toString();
  }

  static const String reading = '/more/reading';
  static const String duas = '/more/duas';
  static const String seerah = '/more/seerah';
  static const String seerahDetail = '/more/seerah/:eventId';
  static String seerahDetailLocation(String eventId) =>
      '/more/seerah/${Uri.encodeComponent(eventId)}';
  static const String podcasts = '/more/podcasts';
  static const String tasbeeh = '/more/tasbeeh';
  static const String khatma = '/more/khatma';
  static const String stats = '/more/stats';
  static const String saved = '/more/saved';
  static const String downloads = '/more/downloads';
  static const String settings = '/more/settings';

  // Debug-only routes
  static const String designGallery = '/design-gallery';
  // TODO(task-10): Remove temporary Task 2 data verification route.
  static const String debugData = '/debug-data';
}
