import 'package:equatable/equatable.dart';

/// Adhan voices ported verbatim from `ADHAN_VOICES` in `reference_web/app.js`.
class AdhanVoice extends Equatable {
  const AdhanVoice({
    required this.id,
    required this.url,
  });

  final String id;
  final String url;

  @override
  List<Object?> get props => [id, url];

  static const List<AdhanVoice> all = [
    AdhanVoice(
      id: 'a1',
      url: 'https://cdn.aladhan.com/audio/adhans/a1.mp3',
    ),
    AdhanVoice(
      id: 'a2',
      url: 'https://cdn.aladhan.com/audio/adhans/a2.mp3',
    ),
    AdhanVoice(
      id: 'a4',
      url: 'https://cdn.aladhan.com/audio/adhans/a4.mp3',
    ),
    AdhanVoice(
      id: 'a9',
      url: 'https://cdn.aladhan.com/audio/adhans/a9.mp3',
    ),
  ];

  static AdhanVoice byId(String id) {
    return all.firstWhere(
      (v) => v.id == id,
      orElse: () => all.first,
    );
  }
}

class PrayerDay extends Equatable {
  const PrayerDay({
    required this.timings,
    required this.hijriDate,
    required this.readableDate,
    required this.methodName,
    this.latitude,
    this.longitude,
  });

  factory PrayerDay.fromJson(Map<String, dynamic> json) {
    final rawTimings = (json['timings'] as Map<String, dynamic>?) ?? const {};
    final date = (json['date'] as Map<String, dynamic>?) ?? const {};
    final hijri = (date['hijri'] as Map<String, dynamic>?) ?? const {};
    final meta = (json['meta'] as Map<String, dynamic>?) ?? const {};
    final method = (meta['method'] as Map<String, dynamic>?) ?? const {};

    return PrayerDay(
      timings: rawTimings.map((k, v) => MapEntry(k, v.toString())),
      hijriDate: (hijri['date'] as String?) ?? '',
      readableDate: (date['readable'] as String?) ?? '',
      methodName: (method['name'] as String?) ?? '',
      latitude: (meta['latitude'] as num?)?.toDouble(),
      longitude: (meta['longitude'] as num?)?.toDouble(),
    );
  }

  final Map<String, String> timings;
  final String hijriDate;
  final String readableDate;
  final String methodName;
  final double? latitude;
  final double? longitude;

  String? timeFor(String prayerKey) => timings[prayerKey];

  Map<String, dynamic> toJson() => {
        'timings': timings,
        'date': {
          'readable': readableDate,
          'hijri': {'date': hijriDate},
        },
        'meta': {
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
          'method': {'name': methodName},
        },
      };

  @override
  List<Object?> get props => [
        timings,
        hijriDate,
        readableDate,
        methodName,
        latitude,
        longitude,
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
