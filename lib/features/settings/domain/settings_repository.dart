import 'package:flutter/material.dart';

/// Repository contract for persisted app settings (`themeMode`, Quran/Mushaf font sizes).
abstract interface class SettingsRepository {
  ThemeMode loadThemeMode();
  Future<void> saveThemeMode(ThemeMode mode);

  double loadQuranFontSize();
  Future<void> saveQuranFontSize(double size);

  double loadMushafFontSize();
  Future<void> saveMushafFontSize(double size);
}
