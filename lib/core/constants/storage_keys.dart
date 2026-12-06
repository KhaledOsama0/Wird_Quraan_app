/// Logical persistence keys ported verbatim from `KEYS` in `reference_web/app.js`.
abstract final class StorageKeys {
  static const String favorites = 'ward_favorite_surahs_v2';
  static const String lastRead = 'ward_last_read_v2';
  static const String theme = 'ward_theme_v2';
  static const String font = 'ward_font_size_v2';
  static const String mushafFont = 'ward_mushaf_font_v1';
  static const String tasbeeh = 'ward_tasbeeh_v2';
  static const String tasbeehTarget = 'ward_tasbeeh_target_v1';
  static const String adhkar = 'ward_adhkar_v2';
  static const String savedAyahs = 'ward_saved_ayahs_v2';
  static const String khatma = 'ward_khatma_v2';
  static const String khatmaWeeklyHistory = 'ward_khatma_weekly_v1';
  static const String city = 'ward_city_v2';
  static const String prayerMethod = 'ward_prayer_method_v1';
  static const String prayerAsrMadhab = 'ward_prayer_madhab_v1';
  static const String prayerPerPrayer = 'ward_prayer_per_prayer_v1';
  static const String prayerCoords = 'ward_prayer_coords_v1';
  static const String prayerLastTimezone = 'ward_prayer_tz_v1';
  static const String prayerNeedsResync = 'ward_prayer_needs_resync';
  static const String prayerNotify = 'ward_prayer_notify_v1';
  static const String prayerLead = 'ward_prayer_lead_v1';
  static const String adhanSound = 'ward_adhan_sound_v1';
  static const String adhanVoice = 'ward_adhan_voice_v1';
  static const String prayerAlertsFired = 'ward_prayer_alerts_fired_v1';
  static const String reciter = 'ward_reciter_v2';
  static const String bookmark = 'ward_reading_bookmark_v1';
  static const String translation = 'ward_translation_v1';
  static const String showTafsir = 'ward_show_tafsir_v1';
  static const String mushafLastPage = 'ward_mushaf_last_page_v1';
}
