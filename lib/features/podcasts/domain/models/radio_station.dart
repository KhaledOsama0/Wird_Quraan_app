import 'package:equatable/equatable.dart';

/// Live Islamic radio station returned by MP3Quran radios API.
class RadioStation extends Equatable {
  const RadioStation({
    required this.id,
    required this.name,
    required this.url,
  });

  factory RadioStation.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id = rawId is num
        ? rawId.toInt()
        : int.tryParse(rawId?.toString() ?? '') ?? 0;
    return RadioStation(
      id: id,
      name: (json['name'] ?? '').toString().trim(),
      url: (json['url'] ?? '').toString().trim(),
    );
  }

  final int id;
  final String name;
  final String url;

  /// Unique engine source identifier distinguishing radio streams from Quran recitations.
  String get engineSourceId => 'radio:${id > 0 ? id : url}';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'url': url,
      };

  /// Priority keywords from `loadRadios` in `reference_web/app.js`.
  static const List<String> priorityKeywords = [
    'السيرة',
    'القرآن',
    'أذكار',
    'تفسير',
    'العفاسي',
    'الحصري',
    'المنشاوي',
    'السديس',
  ];

  static int priorityRank(String stationName) {
    final idx = priorityKeywords.indexWhere(stationName.contains);
    return idx == -1 ? 99 : idx;
  }

  /// Applies the exact priority ranking from `loadRadios` and caps at [limit] (12).
  static List<RadioStation> prioritizeAndLimit(
    List<RadioStation> stations, {
    int limit = 12,
  }) {
    final valid = stations
        .where((s) => s.name.isNotEmpty && s.url.isNotEmpty)
        .toList(growable: false);
    final indexed = [
      for (var i = 0; i < valid.length; i++) (index: i, station: valid[i]),
    ];
    indexed.sort((a, b) {
      final rankCmp = priorityRank(a.station.name)
          .compareTo(priorityRank(b.station.name));
      return rankCmp != 0 ? rankCmp : a.index.compareTo(b.index);
    });
    return indexed
        .take(limit)
        .map((e) => e.station)
        .toList(growable: false);
  }

  @override
  List<Object?> get props => [id, name, url];
}
