import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/storage_keys.dart';
import 'prefs_models.dart';

/// Typed persistence service wrapping [SharedPreferences] for every key in
/// [StorageKeys] (`KEYS` in `reference_web/app.js`) with web-compatible JSON shapes.
class PrefsService {
  PrefsService(this._prefs);

  final SharedPreferences _prefs;

  // Favorites (`ward_favorite_surahs_v2`)
  List<int> getFavorites() {
    final raw = _prefs.getString(StorageKeys.favorites);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => (e as num).toInt()).toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> setFavorites(List<int> surahNumbers) =>
      _prefs.setString(StorageKeys.favorites, jsonEncode(surahNumbers));

  // Last read (`ward_last_read_v2`)
  LastReadPosition? getLastRead() {
    final raw = _prefs.getString(StorageKeys.lastRead);
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return LastReadPosition.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> setLastRead(LastReadPosition position) =>
      _prefs.setString(StorageKeys.lastRead, jsonEncode(position.toJson()));

  // Reading bookmark (`ward_reading_bookmark_v1`)
  ReadingBookmark? getBookmark() {
    final raw = _prefs.getString(StorageKeys.bookmark);
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return ReadingBookmark.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> setBookmark(ReadingBookmark bookmark) =>
      _prefs.setString(StorageKeys.bookmark, jsonEncode(bookmark.toJson()));

  Future<void> clearBookmark() => _prefs.remove(StorageKeys.bookmark);

  // Saved ayahs (`ward_saved_ayahs_v2`)
  List<SavedAyah> getSavedAyahs() {
    final raw = _prefs.getString(StorageKeys.savedAyahs);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => SavedAyah.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> setSavedAyahs(List<SavedAyah> ayahs) => _prefs.setString(
        StorageKeys.savedAyahs,
        jsonEncode(ayahs.map((e) => e.toJson()).toList(growable: false)),
      );

  // Tasbeeh (`ward_tasbeeh_v2`, `ward_tasbeeh_target_v1`)
  int getTasbeehCount() => _prefs.getInt(StorageKeys.tasbeeh) ?? 0;
  Future<void> setTasbeehCount(int count) =>
      _prefs.setInt(StorageKeys.tasbeeh, count);

  int getTasbeehTarget() => _prefs.getInt(StorageKeys.tasbeehTarget) ?? 33;
  Future<void> setTasbeehTarget(int target) =>
      _prefs.setInt(StorageKeys.tasbeehTarget, target);

  // Adhkar progress (`ward_adhkar_v2`)
  AdhkarProgress getAdhkarProgress() {
    final raw = _prefs.getString(StorageKeys.adhkar);
    if (raw == null) return AdhkarProgress.initial();
    try {
      return AdhkarProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return AdhkarProgress.initial();
    }
  }

  Future<void> setAdhkarProgress(AdhkarProgress progress) =>
      _prefs.setString(StorageKeys.adhkar, jsonEncode(progress.toJson()));

  // Khatma progress (`ward_khatma_v2`)
  KhatmaProgress getKhatmaProgress() {
    final raw = _prefs.getString(StorageKeys.khatma);
    if (raw == null) return KhatmaProgress.initial();
    try {
      return KhatmaProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return KhatmaProgress.initial();
    }
  }

  Future<void> setKhatmaProgress(KhatmaProgress progress) =>
      _prefs.setString(StorageKeys.khatma, jsonEncode(progress.toJson()));

  Map<String, int> getKhatmaWeeklyHistory() {
    final raw = _prefs.getString(StorageKeys.khatmaWeeklyHistory);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return const {};
    }
  }

  Future<void> setKhatmaWeeklyHistory(Map<String, int> history) =>
      _prefs.setString(StorageKeys.khatmaWeeklyHistory, jsonEncode(history));

  // City (`ward_city_v2`)
  SavedCity getCity() {
    final raw = _prefs.getString(StorageKeys.city);
    if (raw == null) return SavedCity.defaultCity;
    try {
      return SavedCity.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return SavedCity.defaultCity;
    }
  }

  Future<void> setCity(SavedCity city) =>
      _prefs.setString(StorageKeys.city, jsonEncode(city.toJson()));

  // Prayer settings
  int getPrayerMethod() => _prefs.getInt(StorageKeys.prayerMethod) ?? 5;
  Future<void> setPrayerMethod(int method) =>
      _prefs.setInt(StorageKeys.prayerMethod, method);

  int getPrayerAsrMadhab() => _prefs.getInt(StorageKeys.prayerAsrMadhab) ?? 0;
  Future<void> setPrayerAsrMadhab(int school) =>
      _prefs.setInt(StorageKeys.prayerAsrMadhab, school.clamp(0, 1));

  Map<String, bool> getPrayerPerPrayerEnabled() {
    const defaults = <String, bool>{
      'Fajr': true,
      'Dhuhr': true,
      'Asr': true,
      'Maghrib': true,
      'Isha': true,
    };
    final raw = _prefs.getString(StorageKeys.prayerPerPrayer);
    if (raw == null) return defaults;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in defaults.entries)
          entry.key: decoded.containsKey(entry.key)
              ? decoded[entry.key] == true
              : entry.value,
      };
    } catch (_) {
      return defaults;
    }
  }

  Future<void> setPrayerPerPrayerEnabled(Map<String, bool> map) =>
      _prefs.setString(StorageKeys.prayerPerPrayer, jsonEncode(map));

  SavedPrayerCoords? getPrayerCoords() {
    final raw = _prefs.getString(StorageKeys.prayerCoords);
    if (raw == null) return null;
    try {
      return SavedPrayerCoords.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> setPrayerCoords(SavedPrayerCoords? coords) {
    if (coords == null) {
      return _prefs.remove(StorageKeys.prayerCoords);
    }
    return _prefs.setString(
      StorageKeys.prayerCoords,
      jsonEncode(coords.toJson()),
    );
  }

  String? getPrayerLastTimezone() =>
      _prefs.getString(StorageKeys.prayerLastTimezone);

  Future<void> setPrayerLastTimezone(String tzName) =>
      _prefs.setString(StorageKeys.prayerLastTimezone, tzName);

  bool consumePrayerNeedsResync() {
    final flagged = _prefs.getBool(StorageKeys.prayerNeedsResync) ?? false;
    if (flagged) {
      _prefs.setBool(StorageKeys.prayerNeedsResync, false);
    }
    return flagged;
  }

  bool getPrayerNotify() => _prefs.getBool(StorageKeys.prayerNotify) ?? false;
  Future<void> setPrayerNotify(bool enabled) =>
      _prefs.setBool(StorageKeys.prayerNotify, enabled);

  int getPrayerLeadMinutes() => _prefs.getInt(StorageKeys.prayerLead) ?? 5;
  Future<void> setPrayerLeadMinutes(int minutes) =>
      _prefs.setInt(StorageKeys.prayerLead, minutes);

  bool getAdhanSoundEnabled() => _prefs.getBool(StorageKeys.adhanSound) ?? true;
  Future<void> setAdhanSoundEnabled(bool enabled) =>
      _prefs.setBool(StorageKeys.adhanSound, enabled);

  String getAdhanVoice() => _prefs.getString(StorageKeys.adhanVoice) ?? 'a1';
  Future<void> setAdhanVoice(String voiceKey) =>
      _prefs.setString(StorageKeys.adhanVoice, voiceKey);

  PrayerAlertsFired getPrayerAlertsFired() {
    final raw = _prefs.getString(StorageKeys.prayerAlertsFired);
    if (raw == null) return PrayerAlertsFired.initial();
    try {
      return PrayerAlertsFired.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return PrayerAlertsFired.initial();
    }
  }

  Future<void> setPrayerAlertsFired(PrayerAlertsFired fired) =>
      _prefs.setString(
        StorageKeys.prayerAlertsFired,
        jsonEncode(fired.toJson()),
      );

  // Reader & audio settings
  String getReciter() => _prefs.getString(StorageKeys.reciter) ?? 'afs';
  Future<void> setReciter(String key) =>
      _prefs.setString(StorageKeys.reciter, key);

  String getTranslation() => _prefs.getString(StorageKeys.translation) ?? '';
  Future<void> setTranslation(String edition) =>
      _prefs.setString(StorageKeys.translation, edition);

  bool getShowTafsir() => _prefs.getBool(StorageKeys.showTafsir) ?? false;
  Future<void> setShowTafsir(bool show) =>
      _prefs.setBool(StorageKeys.showTafsir, show);

  // Theme & Font convenience accessors (shared keys with SettingsCubit)
  String getThemeRaw() => _prefs.getString(StorageKeys.theme) ?? 'system';
  Future<void> setThemeRaw(String mode) =>
      _prefs.setString(StorageKeys.theme, mode);

  double getQuranFontSize() => _prefs.getDouble(StorageKeys.font) ?? 29;
  Future<void> setQuranFontSize(double size) =>
      _prefs.setDouble(StorageKeys.font, size);

  double getMushafFontSize() =>
      _prefs.getDouble(StorageKeys.mushafFont) ?? 27;
  Future<void> setMushafFontSize(double size) =>
      _prefs.setDouble(StorageKeys.mushafFont, size);

  int? getMushafLastPage() => _prefs.getInt(StorageKeys.mushafLastPage);
  Future<void> setMushafLastPage(int page) =>
      _prefs.setInt(StorageKeys.mushafLastPage, page.clamp(1, 604));
}
