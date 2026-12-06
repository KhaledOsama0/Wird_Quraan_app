import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/storage_keys.dart';
import '../domain/settings_repository.dart';

/// Persists user appearance and font settings via [SharedPreferences]
/// using the exact logical keys from `reference_web/app.js` (`KEYS`).
class SharedPrefsSettingsRepository implements SettingsRepository {
  SharedPrefsSettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const double defaultQuranFontSize = 29;
  static const double minQuranFontSize = 20;
  static const double maxQuranFontSize = 42;

  static const double defaultMushafFontSize = 27;
  static const double minMushafFontSize = 19;
  static const double maxMushafFontSize = 38;

  @override
  ThemeMode loadThemeMode() {
    final raw = _prefs.getString(StorageKeys.theme);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' || null => ThemeMode.system,
      _ => ThemeMode.system,
    };
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    return _prefs.setString(StorageKeys.theme, value);
  }

  @override
  double loadQuranFontSize() {
    final raw = _prefs.getDouble(StorageKeys.font) ?? defaultQuranFontSize;
    return raw.clamp(minQuranFontSize, maxQuranFontSize).toDouble();
  }

  @override
  Future<void> saveQuranFontSize(double size) {
    final clamped = size.clamp(minQuranFontSize, maxQuranFontSize).toDouble();
    return _prefs.setDouble(StorageKeys.font, clamped);
  }

  @override
  double loadMushafFontSize() {
    final raw =
        _prefs.getDouble(StorageKeys.mushafFont) ?? defaultMushafFontSize;
    return raw.clamp(minMushafFontSize, maxMushafFontSize).toDouble();
  }

  @override
  Future<void> saveMushafFontSize(double size) {
    final clamped = size.clamp(minMushafFontSize, maxMushafFontSize).toDouble();
    return _prefs.setDouble(StorageKeys.mushafFont, clamped);
  }

  @override
  String loadDefaultReciter() => _prefs.getString(StorageKeys.reciter) ?? 'afs';

  @override
  Future<void> saveDefaultReciter(String reciterId) =>
      _prefs.setString(StorageKeys.reciter, reciterId);

  @override
  bool loadShowTafsir() => _prefs.getBool(StorageKeys.showTafsir) ?? false;

  @override
  Future<void> saveShowTafsir(bool show) =>
      _prefs.setBool(StorageKeys.showTafsir, show);

  @override
  String loadTranslation() => _prefs.getString(StorageKeys.translation) ?? '';

  @override
  Future<void> saveTranslation(String edition) =>
      _prefs.setString(StorageKeys.translation, edition);
}
