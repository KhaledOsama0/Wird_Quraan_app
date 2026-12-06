import 'package:equatable/equatable.dart';

class DownloadedAudioItem extends Equatable {
  const DownloadedAudioItem({
    required this.reciterId,
    required this.surahNumber,
    required this.filePath,
    required this.bytes,
    required this.modifiedAt,
  });

  final String reciterId;
  final int surahNumber;
  final String filePath;
  final int bytes;
  final DateTime modifiedAt;

  String get key => '$reciterId:$surahNumber';

  @override
  List<Object?> get props => [reciterId, surahNumber, filePath, bytes, modifiedAt];
}

class ActiveDownloadTask extends Equatable {
  const ActiveDownloadTask({
    required this.reciterId,
    required this.surahNumber,
    this.progress,
    this.receivedBytes = 0,
    this.totalBytes = 0,
  });

  final String reciterId;
  final int surahNumber;
  final double? progress;
  final int receivedBytes;
  final int totalBytes;

  String get key => '$reciterId:$surahNumber';

  @override
  List<Object?> get props =>
      [reciterId, surahNumber, progress, receivedBytes, totalBytes];
}

class AudioDownloadsSnapshot extends Equatable {
  const AudioDownloadsSnapshot({
    this.items = const [],
    this.active = const {},
  });

  final List<DownloadedAudioItem> items;
  final Map<String, ActiveDownloadTask> active;

  bool isDownloaded(String reciterId, int surahNumber) => items.any(
        (item) =>
            item.reciterId == reciterId && item.surahNumber == surahNumber,
      );

  ActiveDownloadTask? activeFor(String reciterId, int surahNumber) =>
      active['$reciterId:$surahNumber'];

  @override
  List<Object?> get props => [items, active];
}
