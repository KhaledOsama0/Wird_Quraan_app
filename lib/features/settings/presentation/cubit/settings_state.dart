import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class SettingsState extends Equatable {
  const SettingsState({
    required this.themeMode,
    required this.quranFontSize,
    required this.mushafFontSize,
    this.defaultReciter = 'afs',
    this.showTafsir = false,
    this.translationEdition = '',
  });

  final ThemeMode themeMode;
  final double quranFontSize;
  final double mushafFontSize;
  final String defaultReciter;
  final bool showTafsir;
  final String translationEdition;

  SettingsState copyWith({
    ThemeMode? themeMode,
    double? quranFontSize,
    double? mushafFontSize,
    String? defaultReciter,
    bool? showTafsir,
    String? translationEdition,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      quranFontSize: quranFontSize ?? this.quranFontSize,
      mushafFontSize: mushafFontSize ?? this.mushafFontSize,
      defaultReciter: defaultReciter ?? this.defaultReciter,
      showTafsir: showTafsir ?? this.showTafsir,
      translationEdition: translationEdition ?? this.translationEdition,
    );
  }

  @override
  List<Object?> get props => [
        themeMode,
        quranFontSize,
        mushafFontSize,
        defaultReciter,
        showTafsir,
        translationEdition,
      ];
}
