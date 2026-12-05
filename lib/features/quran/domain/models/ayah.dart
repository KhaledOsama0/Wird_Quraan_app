import 'package:equatable/equatable.dart';

import 'surah.dart';

class Ayah extends Equatable {
  const Ayah({
    required this.number,
    required this.numberInSurah,
    required this.text,
    required this.juz,
    required this.page,
    this.hizbQuarter,
    this.hasSajda = false,
    this.surahNumber,
    this.surahName,
  });

  factory Ayah.fromJson(Map<String, dynamic> json) {
    final rawSurah = json['surah'];
    final surahMap = rawSurah is Map<String, dynamic> ? rawSurah : null;
    final rawSajda = json['sajda'];
    final sajda = rawSajda == true || rawSajda is Map;

    return Ayah(
      number: (json['number'] as num?)?.toInt() ?? 0,
      numberInSurah: (json['numberInSurah'] as num?)?.toInt() ?? 0,
      text: (json['text'] as String?) ?? '',
      juz: (json['juz'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 0,
      hizbQuarter: (json['hizbQuarter'] as num?)?.toInt(),
      hasSajda: sajda,
      surahNumber: (surahMap?['number'] as num?)?.toInt(),
      surahName: surahMap?['name'] as String?,
    );
  }

  final int number;
  final int numberInSurah;
  final String text;
  final int juz;
  final int page;
  final int? hizbQuarter;
  final bool hasSajda;
  final int? surahNumber;
  final String? surahName;

  Map<String, dynamic> toJson() => {
        'number': number,
        'numberInSurah': numberInSurah,
        'text': text,
        'juz': juz,
        'page': page,
        if (hizbQuarter != null) 'hizbQuarter': hizbQuarter,
        'sajda': hasSajda,
        if (surahNumber != null || surahName != null)
          'surah': {
            if (surahNumber != null) 'number': surahNumber,
            if (surahName != null) 'name': surahName,
          },
      };

  @override
  List<Object?> get props => [
        number,
        numberInSurah,
        text,
        juz,
        page,
        hizbQuarter,
        hasSajda,
        surahNumber,
        surahName,
      ];
}

class SurahDetail extends Equatable {
  const SurahDetail({
    required this.surah,
    required this.ayahs,
    this.editionIdentifier,
  });

  factory SurahDetail.fromJson(Map<String, dynamic> json) {
    final surah = Surah.fromJson(json);
    final rawAyahs = (json['ayahs'] as List<dynamic>?) ?? const [];
    final edition = json['edition'] as Map<String, dynamic>?;
    return SurahDetail(
      surah: surah,
      ayahs: rawAyahs
          .map((e) => Ayah.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      editionIdentifier: edition?['identifier'] as String?,
    );
  }

  final Surah surah;
  final List<Ayah> ayahs;
  final String? editionIdentifier;

  Map<String, dynamic> toJson() => {
        ...surah.toJson(),
        'ayahs': ayahs.map((a) => a.toJson()).toList(growable: false),
        if (editionIdentifier != null)
          'edition': {'identifier': editionIdentifier},
      };

  @override
  List<Object?> get props => [surah, ayahs, editionIdentifier];
}
