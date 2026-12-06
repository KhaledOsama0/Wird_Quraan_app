import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../../quran/domain/models/ayah_timing.dart';
import '../../../quran/domain/models/reciter.dart';
import '../../domain/models/downloaded_audio_item.dart';
import '../../domain/ward_audio_engine.dart';

class AudioNotice extends Equatable {
  const AudioNotice({required this.id, required this.message});

  final int id;
  final String message;

  @override
  List<Object?> get props => [id, message];
}

class AudioState extends Equatable {
  const AudioState({
    this.surahNumber = 1,
    this.surahName = 'سُورَةُ ٱلْفَاتِحَةِ',
    this.reciterId = 'afs',
    this.playing = false,
    this.status = AudioEngineStatus.idle,
    this.position = Duration.zero,
    this.bufferedPosition = Duration.zero,
    this.engineDuration,
    this.speed = 1.0,
    this.volume = 1.0,
    this.repeatSurah = false,
    this.repeatAyahEnabled = false,
    this.repeatAyahCount = 1,
    this.repeatAyahDone = 0,
    this.timings,
    this.currentAyah,
    this.isPlayingLocalFile = false,
    this.statusText = AppStrings.playerReadyPrompt,
    this.downloads = const AudioDownloadsSnapshot(),
    this.floatingDismissed = false,
    this.notice,
  });

  final int surahNumber;
  final String surahName;
  final String reciterId;
  final bool playing;
  final AudioEngineStatus status;
  final Duration position;
  final Duration bufferedPosition;
  final Duration? engineDuration;
  final double speed;
  final double volume;
  final bool repeatSurah;
  final bool repeatAyahEnabled;
  final int repeatAyahCount;
  final int repeatAyahDone;
  final SurahTimings? timings;
  final int? currentAyah;
  final bool isPlayingLocalFile;
  final String statusText;
  final AudioDownloadsSnapshot downloads;
  final bool floatingDismissed;
  final AudioNotice? notice;

  Reciter get reciter => Reciter.byId(reciterId);

  List<AyahTiming> get timingRows => timings?.rows ?? const [];
  bool get hasTimings => timingRows.isNotEmpty;

  bool get isCurrentDownloaded => downloads.isDownloaded(reciterId, surahNumber);
  ActiveDownloadTask? get activeCurrentDownload =>
      downloads.activeFor(reciterId, surahNumber);

  Duration? get effectiveDuration {
    if (timingRows.isNotEmpty) {
      final ms = (timingRows.last.endSeconds * 1000).round();
      if (ms > 0) return Duration(milliseconds: ms);
    }
    final d = engineDuration;
    if (d != null && d > Duration.zero && d <= const Duration(hours: 8)) {
      return d;
    }
    return null;
  }

  String get elapsedText => ArabicTextUtils.timeText(position.inSeconds);

  String get durationText {
    final d = effectiveDuration;
    if (d == null) return AppStrings.playerDurationUnavailable;
    return ArabicTextUtils.timeText(d.inSeconds);
  }

  double get seekProgress {
    final d = effectiveDuration;
    if (d == null || d.inMilliseconds <= 0) return 0;
    return (position.inMilliseconds / d.inMilliseconds).clamp(0.0, 1.0);
  }

  AudioState copyWith({
    int? surahNumber,
    String? surahName,
    String? reciterId,
    bool? playing,
    AudioEngineStatus? status,
    Duration? position,
    Duration? bufferedPosition,
    Duration? engineDuration,
    bool clearEngineDuration = false,
    double? speed,
    double? volume,
    bool? repeatSurah,
    bool? repeatAyahEnabled,
    int? repeatAyahCount,
    int? repeatAyahDone,
    SurahTimings? timings,
    bool clearTimings = false,
    int? currentAyah,
    bool clearCurrentAyah = false,
    bool? isPlayingLocalFile,
    String? statusText,
    AudioDownloadsSnapshot? downloads,
    bool? floatingDismissed,
    AudioNotice? notice,
  }) {
    return AudioState(
      surahNumber: surahNumber ?? this.surahNumber,
      surahName: surahName ?? this.surahName,
      reciterId: reciterId ?? this.reciterId,
      playing: playing ?? this.playing,
      status: status ?? this.status,
      position: position ?? this.position,
      bufferedPosition: bufferedPosition ?? this.bufferedPosition,
      engineDuration:
          clearEngineDuration ? null : (engineDuration ?? this.engineDuration),
      speed: speed ?? this.speed,
      volume: volume ?? this.volume,
      repeatSurah: repeatSurah ?? this.repeatSurah,
      repeatAyahEnabled: repeatAyahEnabled ?? this.repeatAyahEnabled,
      repeatAyahCount: repeatAyahCount ?? this.repeatAyahCount,
      repeatAyahDone: repeatAyahDone ?? this.repeatAyahDone,
      timings: clearTimings ? null : (timings ?? this.timings),
      currentAyah: clearCurrentAyah ? null : (currentAyah ?? this.currentAyah),
      isPlayingLocalFile: isPlayingLocalFile ?? this.isPlayingLocalFile,
      statusText: statusText ?? this.statusText,
      downloads: downloads ?? this.downloads,
      floatingDismissed: floatingDismissed ?? this.floatingDismissed,
      notice: notice ?? this.notice,
    );
  }

  @override
  List<Object?> get props => [
        surahNumber,
        surahName,
        reciterId,
        playing,
        status,
        position,
        bufferedPosition,
        engineDuration,
        speed,
        volume,
        repeatSurah,
        repeatAyahEnabled,
        repeatAyahCount,
        repeatAyahDone,
        timings,
        currentAyah,
        isPlayingLocalFile,
        statusText,
        downloads,
        floatingDismissed,
        notice,
      ];
}
