import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class SettingsState extends Equatable {
  const SettingsState({
    required this.themeMode,
    required this.quranFontSize,
    required this.mushafFontSize,
  });

  final ThemeMode themeMode;
  final double quranFontSize;
  final double mushafFontSize;

  SettingsState copyWith({
    ThemeMode? themeMode,
    double? quranFontSize,
    double? mushafFontSize,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      quranFontSize: quranFontSize ?? this.quranFontSize,
      mushafFontSize: mushafFontSize ?? this.mushafFontSize,
    );
  }

  @override
  List<Object?> get props => [themeMode, quranFontSize, mushafFontSize];
}
