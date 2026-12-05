import 'package:equatable/equatable.dart';

import 'ayah.dart';

class MushafPage extends Equatable {
  const MushafPage({
    required this.pageNumber,
    required this.ayahs,
  });

  factory MushafPage.fromJson(Map<String, dynamic> json) {
    final rawAyahs = (json['ayahs'] as List<dynamic>?) ?? const [];
    return MushafPage(
      pageNumber: (json['number'] as num?)?.toInt() ?? 1,
      ayahs: rawAyahs
          .map((e) => Ayah.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  final int pageNumber;
  final List<Ayah> ayahs;

  int get juz => ayahs.isNotEmpty ? ayahs.first.juz : 0;
  String? get firstSurahName => ayahs.isNotEmpty ? ayahs.first.surahName : null;

  Map<String, dynamic> toJson() => {
        'number': pageNumber,
        'ayahs': ayahs.map((a) => a.toJson()).toList(growable: false),
      };

  @override
  List<Object?> get props => [pageNumber, ayahs];
}

class QuranSearchMatch extends Equatable {
  const QuranSearchMatch({
    required this.number,
    required this.numberInSurah,
    required this.text,
    required this.surahNumber,
    required this.surahName,
  });

  factory QuranSearchMatch.fromJson(Map<String, dynamic> json) {
    final surah = (json['surah'] as Map<String, dynamic>?) ?? const {};
    return QuranSearchMatch(
      number: (json['number'] as num?)?.toInt() ?? 0,
      numberInSurah: (json['numberInSurah'] as num?)?.toInt() ?? 0,
      text: (json['text'] as String?) ?? '',
      surahNumber: (surah['number'] as num?)?.toInt() ?? 0,
      surahName: (surah['name'] as String?) ?? '',
    );
  }

  final int number;
  final int numberInSurah;
  final String text;
  final int surahNumber;
  final String surahName;

  Map<String, dynamic> toJson() => {
        'number': number,
        'numberInSurah': numberInSurah,
        'text': text,
        'surah': {
          'number': surahNumber,
          'name': surahName,
        },
      };

  @override
  List<Object?> get props =>
      [number, numberInSurah, text, surahNumber, surahName];
}

class TafsirEntry extends Equatable {
  const TafsirEntry({
    required this.surahNumber,
    required this.ayahNumber,
    required this.text,
    this.surahName,
    this.editionIdentifier = 'ar.muyassar',
  });

  factory TafsirEntry.fromJson(Map<String, dynamic> json) {
    final surah = (json['surah'] as Map<String, dynamic>?) ?? const {};
    final edition = (json['edition'] as Map<String, dynamic>?) ?? const {};
    return TafsirEntry(
      surahNumber: (surah['number'] as num?)?.toInt() ?? 0,
      ayahNumber: (json['numberInSurah'] as num?)?.toInt() ?? 0,
      text: (json['text'] as String?) ?? '',
      surahName: surah['name'] as String?,
      editionIdentifier:
          (edition['identifier'] as String?) ?? 'ar.muyassar',
    );
  }

  final int surahNumber;
  final int ayahNumber;
  final String text;
  final String? surahName;
  final String editionIdentifier;

  Map<String, dynamic> toJson() => {
        'numberInSurah': ayahNumber,
        'text': text,
        'surah': {
          'number': surahNumber,
          if (surahName != null) 'name': surahName,
        },
        'edition': {'identifier': editionIdentifier},
      };

  @override
  List<Object?> get props => [
        surahNumber,
        ayahNumber,
        text,
        surahName,
        editionIdentifier,
      ];
}
