import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/shared_prefs_settings_repository.dart';
import '../../domain/settings_repository.dart';
import 'settings_state.dart';

/// Manages app-wide theme mode (system/light/dark) and Quran/Mushaf font sizes.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repository)
      : super(
          SettingsState(
            themeMode: _repository.loadThemeMode(),
            quranFontSize: _repository.loadQuranFontSize(),
            mushafFontSize: _repository.loadMushafFontSize(),
            defaultReciter: _repository.loadDefaultReciter(),
            showTafsir: _repository.loadShowTafsir(),
            translationEdition: _repository.loadTranslation(),
          ),
        );

  final SettingsRepository _repository;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state.themeMode == mode) return;
    emit(state.copyWith(themeMode: mode));
    await _repository.saveThemeMode(mode);
  }

  Future<void> cycleThemeMode(Brightness currentPlatformBrightness) async {
    final next = switch (state.themeMode) {
      ThemeMode.system => currentPlatformBrightness == Brightness.dark
          ? ThemeMode.light
          : ThemeMode.dark,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.light,
    };
    await setThemeMode(next);
  }

  Future<void> setQuranFontSize(double size) async {
    final clamped = size
        .clamp(
          SharedPrefsSettingsRepository.minQuranFontSize,
          SharedPrefsSettingsRepository.maxQuranFontSize,
        )
        .toDouble();
    if (state.quranFontSize == clamped) return;
    emit(state.copyWith(quranFontSize: clamped));
    await _repository.saveQuranFontSize(clamped);
  }

  Future<void> increaseQuranFont() =>
      setQuranFontSize(state.quranFontSize + 2);

  Future<void> decreaseQuranFont() =>
      setQuranFontSize(state.quranFontSize - 2);

  Future<void> resetQuranFont() =>
      setQuranFontSize(SharedPrefsSettingsRepository.defaultQuranFontSize);

  Future<void> setMushafFontSize(double size) async {
    final clamped = size
        .clamp(
          SharedPrefsSettingsRepository.minMushafFontSize,
          SharedPrefsSettingsRepository.maxMushafFontSize,
        )
        .toDouble();
    if (state.mushafFontSize == clamped) return;
    emit(state.copyWith(mushafFontSize: clamped));
    await _repository.saveMushafFontSize(clamped);
  }

  Future<void> resetMushafFont() =>
      setMushafFontSize(SharedPrefsSettingsRepository.defaultMushafFontSize);

  Future<void> setDefaultReciter(String reciterId) async {
    if (state.defaultReciter == reciterId) return;
    emit(state.copyWith(defaultReciter: reciterId));
    await _repository.saveDefaultReciter(reciterId);
  }

  Future<void> setShowTafsir(bool show) async {
    if (state.showTafsir == show) return;
    emit(state.copyWith(showTafsir: show));
    await _repository.saveShowTafsir(show);
  }

  Future<void> setTranslationEdition(String edition) async {
    if (state.translationEdition == edition) return;
    emit(state.copyWith(translationEdition: edition));
    await _repository.saveTranslation(edition);
  }
}
