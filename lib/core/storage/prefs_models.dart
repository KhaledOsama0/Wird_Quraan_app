import 'package:equatable/equatable.dart';

import '../utils/arabic_text_utils.dart';

class LastReadPosition extends Equatable {
  const LastReadPosition({
    required this.surah,
    required this.ayah,
    this.page,
    this.source = 'reader',
  });

  factory LastReadPosition.fromJson(Map<String, dynamic> json) {
    return LastReadPosition(
      surah: (json['surah'] as num).toInt(),
      ayah: (json['ayah'] as num).toInt(),
      page: (json['page'] as num?)?.toInt(),
      source: (json['source'] as String?) ?? 'reader',
    );
  }

  final int surah;
  final int ayah;
  final int? page;
  final String source;

  Map<String, dynamic> toJson() => {
        'surah': surah,
        'ayah': ayah,
        if (page != null) 'page': page,
        'source': source,
      };

  @override
  List<Object?> get props => [surah, ayah, page, source];
}

class ReadingBookmark extends Equatable {
  const ReadingBookmark({
    required this.surah,
    required this.ayah,
    required this.page,
    this.source = 'mushaf',
  });

  factory ReadingBookmark.fromJson(Map<String, dynamic> json) {
    return ReadingBookmark(
      surah: (json['surah'] as num).toInt(),
      ayah: (json['ayah'] as num).toInt(),
      page: (json['page'] as num?)?.toInt() ?? 1,
      source: (json['source'] as String?) ?? 'mushaf',
    );
  }

  final int surah;
  final int ayah;
  final int page;
  final String source;

  Map<String, dynamic> toJson() => {
        'surah': surah,
        'ayah': ayah,
        'page': page,
        'source': source,
      };

  @override
  List<Object?> get props => [surah, ayah, page, source];
}

class SavedAyah extends Equatable {
  const SavedAyah({
    required this.key,
    required this.surah,
    required this.ayah,
    required this.surahName,
    required this.text,
  });

  factory SavedAyah.fromJson(Map<String, dynamic> json) {
    return SavedAyah(
      key: json['key'] as String,
      surah: (json['surah'] as num).toInt(),
      ayah: (json['ayah'] as num).toInt(),
      surahName: (json['surahName'] as String?) ?? '',
      text: (json['text'] as String?) ?? '',
    );
  }

  final String key;
  final int surah;
  final int ayah;
  final String surahName;
  final String text;

  Map<String, dynamic> toJson() => {
        'key': key,
        'surah': surah,
        'ayah': ayah,
        'surahName': surahName,
        'text': text,
      };

  @override
  List<Object?> get props => [key, surah, ayah, surahName, text];
}

class AdhkarProgress extends Equatable {
  const AdhkarProgress({
    required this.date,
    required this.counts,
  });

  factory AdhkarProgress.initial() => AdhkarProgress(
        date: ArabicTextUtils.localDate(),
        counts: const {},
      );

  factory AdhkarProgress.fromJson(Map<String, dynamic> json) {
    final rawCounts = (json['counts'] as Map<String, dynamic>?) ?? const {};
    return AdhkarProgress(
      date: (json['date'] as String?) ?? ArabicTextUtils.localDate(),
      counts: rawCounts.map((k, v) => MapEntry(k, (v as num).toInt())),
    );
  }

  final String date;
  final Map<String, int> counts;

  Map<String, dynamic> toJson() => {
        'date': date,
        'counts': counts,
      };

  @override
  List<Object?> get props => [date, counts];
}

class KhatmaProgress extends Equatable {
  const KhatmaProgress({
    required this.days,
    required this.pages,
    required this.daily,
    required this.date,
  });

  factory KhatmaProgress.initial() => KhatmaProgress(
        days: 30,
        pages: 0,
        daily: 0,
        date: ArabicTextUtils.localDate(),
      );

  factory KhatmaProgress.fromJson(Map<String, dynamic> json) {
    return KhatmaProgress(
      days: (json['days'] as num?)?.toInt() ?? 30,
      pages: (json['pages'] as num?)?.toInt() ?? 0,
      daily: (json['daily'] as num?)?.toInt() ?? 0,
      date: (json['date'] as String?) ?? ArabicTextUtils.localDate(),
    );
  }

  final int days;
  final int pages;
  final int daily;
  final String date;

  Map<String, dynamic> toJson() => {
        'days': days,
        'pages': pages,
        'daily': daily,
        'date': date,
      };

  @override
  List<Object?> get props => [days, pages, daily, date];
}

class SavedCity extends Equatable {
  const SavedCity({
    required this.city,
    required this.country,
  });

  static const SavedCity defaultCity = SavedCity(
    city: 'المنصورة',
    country: 'مصر',
  );

  factory SavedCity.fromJson(Map<String, dynamic> json) {
    return SavedCity(
      city: (json['city'] as String?) ?? defaultCity.city,
      country: (json['country'] as String?) ?? defaultCity.country,
    );
  }

  final String city;
  final String country;

  Map<String, dynamic> toJson() => {
        'city': city,
        'country': country,
      };

  @override
  List<Object?> get props => [city, country];
}

class SavedPrayerCoords extends Equatable {
  const SavedPrayerCoords({
    required this.latitude,
    required this.longitude,
    required this.label,
    required this.isGps,
  });

  factory SavedPrayerCoords.fromJson(Map<String, dynamic> json) {
    return SavedPrayerCoords(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      label: (json['label'] as String?) ?? '',
      isGps: json['isGps'] == true,
    );
  }

  final double latitude;
  final double longitude;
  final String label;
  final bool isGps;

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'label': label,
        'isGps': isGps,
      };

  @override
  List<Object?> get props => [latitude, longitude, label, isGps];
}

class PrayerAlertsFired extends Equatable {
  const PrayerAlertsFired({
    required this.date,
    required this.keys,
  });

  factory PrayerAlertsFired.initial() => PrayerAlertsFired(
        date: ArabicTextUtils.localDate(),
        keys: const {},
      );

  factory PrayerAlertsFired.fromJson(Map<String, dynamic> json) {
    final rawKeys = (json['keys'] as Map<String, dynamic>?) ?? const {};
    return PrayerAlertsFired(
      date: (json['date'] as String?) ?? ArabicTextUtils.localDate(),
      keys: rawKeys.map((k, v) => MapEntry(k, v == true)),
    );
  }

  final String date;
  final Map<String, bool> keys;

  Map<String, dynamic> toJson() => {
        'date': date,
        'keys': keys,
      };

  @override
  List<Object?> get props => [date, keys];
}
