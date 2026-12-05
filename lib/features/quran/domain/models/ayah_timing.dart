import 'package:equatable/equatable.dart';

class TimingRead extends Equatable {
  const TimingRead({
    required this.id,
    required this.name,
    required this.folderUrl,
    this.rewaya,
  });

  factory TimingRead.fromJson(Map<String, dynamic> json) {
    return TimingRead(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      folderUrl: (json['folder_url'] as String?) ?? '',
      rewaya: json['rewaya'] as String?,
    );
  }

  final int id;
  final String name;
  final String folderUrl;
  final String? rewaya;

  String get normalizedFolder => normalizeFolderUrl(folderUrl);

  static String normalizeFolderUrl(String? url) {
    return (url ?? '')
        .replaceFirst(RegExp(r'^http:'), 'https:')
        .replaceFirst(RegExp(r'/$'), '')
        .toLowerCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'folder_url': folderUrl,
        if (rewaya != null) 'rewaya': rewaya,
      };

  @override
  List<Object?> get props => [id, name, folderUrl, rewaya];
}

class AyahTiming extends Equatable {
  const AyahTiming({
    required this.ayah,
    required this.startSeconds,
    required this.endSeconds,
  });

  factory AyahTiming.fromApiJson(Map<String, dynamic> json) {
    final startMs = (json['start_time'] as num?)?.toDouble() ?? 0;
    final endMs = (json['end_time'] as num?)?.toDouble() ?? 0;
    return AyahTiming(
      ayah: (json['ayah'] as num?)?.toInt() ?? 0,
      startSeconds: startMs / 1000.0,
      endSeconds: endMs / 1000.0,
    );
  }

  factory AyahTiming.fromJson(Map<String, dynamic> json) {
    return AyahTiming(
      ayah: (json['ayah'] as num).toInt(),
      startSeconds: (json['start'] as num).toDouble(),
      endSeconds: (json['end'] as num).toDouble(),
    );
  }

  final int ayah;
  final double startSeconds;
  final double endSeconds;

  bool get isValid =>
      ayah > 0 &&
      startSeconds.isFinite &&
      endSeconds.isFinite &&
      endSeconds > startSeconds;

  Map<String, dynamic> toJson() => {
        'ayah': ayah,
        'start': startSeconds,
        'end': endSeconds,
      };

  @override
  List<Object?> get props => [ayah, startSeconds, endSeconds];
}

class SurahTimings extends Equatable {
  const SurahTimings({
    required this.readId,
    required this.surahNumber,
    required this.reciterId,
    required this.rows,
  });

  factory SurahTimings.fromJson(Map<String, dynamic> json) {
    final rawRows = (json['rows'] as List<dynamic>?) ?? const [];
    return SurahTimings(
      readId: (json['readId'] as num).toInt(),
      surahNumber: (json['surahNumber'] as num).toInt(),
      reciterId: json['reciterId'] as String,
      rows: rawRows
          .map((e) => AyahTiming.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  final int readId;
  final int surahNumber;
  final String reciterId;
  final List<AyahTiming> rows;

  AyahTiming? rowAt(double seconds) {
    for (final row in rows) {
      if (seconds >= row.startSeconds && seconds < row.endSeconds) {
        return row;
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'readId': readId,
        'surahNumber': surahNumber,
        'reciterId': reciterId,
        'rows': rows.map((r) => r.toJson()).toList(growable: false),
      };

  @override
  List<Object?> get props => [readId, surahNumber, reciterId, rows];
}
