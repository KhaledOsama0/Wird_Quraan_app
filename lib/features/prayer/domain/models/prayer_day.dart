import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/arabic_text_utils.dart';

/// Ordered daily prayer keys displayed on the Prayer screen (matching `prayerNames` in `app.js`).
const List<String> prayerDisplayOrder = [
  'Fajr',
  'Sunrise',
  'Dhuhr',
  'Asr',
  'Maghrib',
  'Isha',
];

/// Obligatory prayers eligible for Adhan & reminder notifications.
const List<String> prayerAlertOrder = [
  'Fajr',
  'Dhuhr',
  'Asr',
  'Maghrib',
  'Isha',
];

String arabicPrayerName(String key) {
  switch (key) {
    case 'Fajr':
      return AppStrings.prayerFajr;
    case 'Sunrise':
      return AppStrings.prayerSunrise;
    case 'Dhuhr':
      return AppStrings.prayerDhuhr;
    case 'Asr':
      return AppStrings.prayerAsr;
    case 'Maghrib':
      return AppStrings.prayerMaghrib;
    case 'Isha':
      return AppStrings.prayerIsha;
    default:
      return key;
  }
}

/// Adhan voices ported verbatim from `ADHAN_VOICES` in `reference_web/app.js`.
class AdhanVoice extends Equatable {
  const AdhanVoice({
    required this.id,
    required this.url,
    required this.rawResourceName,
    required this.assetPath,
    required this.label,
    required this.channelId,
    this.isChime = false,
  });

  final String id;
  final String url;
  final String rawResourceName;
  final String assetPath;
  final String label;
  final String channelId;
  final bool isChime;

  @override
  List<Object?> get props => [id, url, rawResourceName, assetPath, channelId, isChime];

  static const List<AdhanVoice> all = [
    AdhanVoice(
      id: 'a1',
      url: 'https://cdn.aladhan.com/audio/adhans/a1.mp3',
      rawResourceName: 'adhan_a1',
      assetPath: 'assets/audio/adhan_a1.mp3',
      label: AppStrings.adhanVoiceA1,
      channelId: 'ward_prayer_adhan_a1_v1',
    ),
    AdhanVoice(
      id: 'a2',
      url: 'https://cdn.aladhan.com/audio/adhans/a2.mp3',
      rawResourceName: 'adhan_a2',
      assetPath: 'assets/audio/adhan_a2.mp3',
      label: AppStrings.adhanVoiceA2,
      channelId: 'ward_prayer_adhan_a2_v1',
    ),
    AdhanVoice(
      id: 'a4',
      url: 'https://cdn.aladhan.com/audio/adhans/a4.mp3',
      rawResourceName: 'adhan_a4',
      assetPath: 'assets/audio/adhan_a4.mp3',
      label: AppStrings.adhanVoiceA4,
      channelId: 'ward_prayer_adhan_a4_v1',
    ),
    AdhanVoice(
      id: 'a9',
      url: 'https://cdn.aladhan.com/audio/adhans/a9.mp3',
      rawResourceName: 'adhan_a9',
      assetPath: 'assets/audio/adhan_a9.mp3',
      label: AppStrings.adhanVoiceA9,
      channelId: 'ward_prayer_adhan_a9_v1',
    ),
  ];

  static const AdhanVoice chime = AdhanVoice(
    id: 'chime',
    url: '',
    rawResourceName: 'adhan_chime',
    assetPath: 'assets/audio/adhan_chime.wav',
    label: AppStrings.adhanVoiceChime,
    channelId: 'ward_prayer_adhan_chime_v1',
    isChime: true,
  );

  static const List<AdhanVoice> allAlertVoices = [...all, chime];

  static AdhanVoice byId(String id) {
    return allAlertVoices.firstWhere(
      (v) => v.id == id,
      orElse: () => all.first,
    );
  }
}

/// Calculation methods matching `#prayer-method` options in `reference_web/index.html`.
class CalculationMethodOption extends Equatable {
  const CalculationMethodOption({
    required this.id,
    required this.nameAr,
  });

  final int id;
  final String nameAr;

  static const int defaultMethodId = 5;

  static const List<CalculationMethodOption> all = [
    CalculationMethodOption(id: 5, nameAr: 'الهيئة المصرية للمساحة'),
    CalculationMethodOption(id: 4, nameAr: 'أم القرى (مكة المكرمة)'),
    CalculationMethodOption(id: 3, nameAr: 'رابطة العالم الإسلامي'),
    CalculationMethodOption(id: 2, nameAr: 'الجمعية الإسلامية بأمريكا الشمالية'),
    CalculationMethodOption(id: 1, nameAr: 'جامعة العلوم الإسلامية بكراتشي'),
    CalculationMethodOption(id: 8, nameAr: 'منطقة الخليج'),
    CalculationMethodOption(id: 9, nameAr: 'الكويت'),
    CalculationMethodOption(id: 10, nameAr: 'قطر'),
    CalculationMethodOption(id: 16, nameAr: 'دبي'),
  ];

  static CalculationMethodOption byId(int id) {
    return all.firstWhere(
      (m) => m.id == id,
      orElse: () => all.first,
    );
  }

  @override
  List<Object?> get props => [id, nameAr];
}

/// Curated Arabic/Islamic cities with coordinates for quick picking & offline fallback.
class PrayerCityPreset extends Equatable {
  const PrayerCityPreset({
    required this.city,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.defaultMethod = 5,
  });

  final String city;
  final String country;
  final double latitude;
  final double longitude;
  final int defaultMethod;

  String get displayLabel => '$city، $country';

  static const List<PrayerCityPreset> presets = [
    PrayerCityPreset(
      city: 'المنصورة',
      country: 'مصر',
      latitude: 31.0409,
      longitude: 31.3785,
      defaultMethod: 5,
    ),
    PrayerCityPreset(
      city: 'القاهرة',
      country: 'مصر',
      latitude: 30.0444,
      longitude: 31.2357,
      defaultMethod: 5,
    ),
    PrayerCityPreset(
      city: 'الإسكندرية',
      country: 'مصر',
      latitude: 31.2001,
      longitude: 29.9187,
      defaultMethod: 5,
    ),
    PrayerCityPreset(
      city: 'مكة المكرمة',
      country: 'السعودية',
      latitude: 21.3891,
      longitude: 39.8579,
      defaultMethod: 4,
    ),
    PrayerCityPreset(
      city: 'المدينة المنورة',
      country: 'السعودية',
      latitude: 24.5247,
      longitude: 39.5692,
      defaultMethod: 4,
    ),
    PrayerCityPreset(
      city: 'الرياض',
      country: 'السعودية',
      latitude: 24.7136,
      longitude: 46.6753,
      defaultMethod: 4,
    ),
    PrayerCityPreset(
      city: 'جدة',
      country: 'السعودية',
      latitude: 21.4858,
      longitude: 39.1925,
      defaultMethod: 4,
    ),
    PrayerCityPreset(
      city: 'دبي',
      country: 'الإمارات',
      latitude: 25.2048,
      longitude: 55.2708,
      defaultMethod: 16,
    ),
    PrayerCityPreset(
      city: 'أبوظبي',
      country: 'الإمارات',
      latitude: 24.4539,
      longitude: 54.3773,
      defaultMethod: 8,
    ),
    PrayerCityPreset(
      city: 'الدوحة',
      country: 'قطر',
      latitude: 25.2854,
      longitude: 51.5310,
      defaultMethod: 10,
    ),
    PrayerCityPreset(
      city: 'الكويت',
      country: 'الكويت',
      latitude: 29.3759,
      longitude: 47.9774,
      defaultMethod: 9,
    ),
    PrayerCityPreset(
      city: 'عمّان',
      country: 'الأردن',
      latitude: 31.9454,
      longitude: 35.9284,
      defaultMethod: 3,
    ),
    PrayerCityPreset(
      city: 'بيروت',
      country: 'لبنان',
      latitude: 33.8938,
      longitude: 35.5018,
      defaultMethod: 3,
    ),
    PrayerCityPreset(
      city: 'بغداد',
      country: 'العراق',
      latitude: 33.3152,
      longitude: 44.3661,
      defaultMethod: 3,
    ),
    PrayerCityPreset(
      city: 'الرباط',
      country: 'المغرب',
      latitude: 34.0209,
      longitude: -6.8416,
      defaultMethod: 3,
    ),
    PrayerCityPreset(
      city: 'تونس',
      country: 'تونس',
      latitude: 36.8065,
      longitude: 10.1815,
      defaultMethod: 3,
    ),
    PrayerCityPreset(
      city: 'الجزائر',
      country: 'الجزائر',
      latitude: 36.7538,
      longitude: 3.0588,
      defaultMethod: 3,
    ),
  ];

  static PrayerCityPreset? findMatch(String city, String country) {
    final normCity = ArabicTextUtils.normalize(city);
    final normCountry = ArabicTextUtils.normalize(country);
    for (final preset in presets) {
      if (ArabicTextUtils.normalize(preset.city) == normCity &&
          (normCountry.isEmpty ||
              ArabicTextUtils.normalize(preset.country) == normCountry)) {
        return preset;
      }
    }
    return null;
  }

  @override
  List<Object?> get props => [city, country, latitude, longitude, defaultMethod];
}

class PrayerDay extends Equatable {
  const PrayerDay({
    required this.timings,
    required this.hijriDate,
    required this.readableDate,
    required this.methodName,
    this.gregorianDateKey = '',
    this.latitude,
    this.longitude,
    this.isLocalFallback = false,
  });

  factory PrayerDay.fromJson(
    Map<String, dynamic> json, {
    bool isLocalFallback = false,
  }) {
    final rawTimings = (json['timings'] as Map<String, dynamic>?) ?? const {};
    final date = (json['date'] as Map<String, dynamic>?) ?? const {};
    final hijri = (date['hijri'] as Map<String, dynamic>?) ?? const {};
    final gregorian = (date['gregorian'] as Map<String, dynamic>?) ?? const {};
    final meta = (json['meta'] as Map<String, dynamic>?) ?? const {};
    final method = (meta['method'] as Map<String, dynamic>?) ?? const {};

    return PrayerDay(
      timings: rawTimings.map((k, v) => MapEntry(k, v.toString())),
      hijriDate: (hijri['date'] as String?) ?? '',
      readableDate: (date['readable'] as String?) ?? '',
      methodName: (method['name'] as String?) ?? '',
      gregorianDateKey: (gregorian['date'] as String?) ?? '',
      latitude: (meta['latitude'] as num?)?.toDouble(),
      longitude: (meta['longitude'] as num?)?.toDouble(),
      isLocalFallback: isLocalFallback || json['isLocalFallback'] == true,
    );
  }

  final Map<String, String> timings;
  final String hijriDate;
  final String readableDate;
  final String methodName;
  final String gregorianDateKey;
  final double? latitude;
  final double? longitude;
  final bool isLocalFallback;

  String? timeFor(String prayerKey) => timings[prayerKey];

  Map<String, dynamic> toJson() => {
        'timings': timings,
        'date': {
          'readable': readableDate,
          'hijri': {'date': hijriDate},
          if (gregorianDateKey.isNotEmpty)
            'gregorian': {'date': gregorianDateKey},
        },
        'meta': {
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
          'method': {'name': methodName},
        },
        if (isLocalFallback) 'isLocalFallback': true,
      };

  @override
  List<Object?> get props => [
        timings,
        hijriDate,
        readableDate,
        methodName,
        gregorianDateKey,
        latitude,
        longitude,
        isLocalFallback,
      ];
}

class QiblaDirection extends Equatable {
  const QiblaDirection({
    required this.latitude,
    required this.longitude,
    required this.direction,
  });

  factory QiblaDirection.fromJson(Map<String, dynamic> json) {
    return QiblaDirection(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      direction: (json['direction'] as num).toDouble(),
    );
  }

  final double latitude;
  final double longitude;
  final double direction;

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'direction': direction,
      };

  @override
  List<Object?> get props => [latitude, longitude, direction];
}
