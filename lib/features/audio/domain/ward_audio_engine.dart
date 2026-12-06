import 'package:equatable/equatable.dart';

enum AudioEngineStatus {
  idle,
  loading,
  buffering,
  ready,
  completed,
  error,
}

class AudioEngineSnapshot extends Equatable {
  const AudioEngineSnapshot({
    this.sourceId,
    this.playing = false,
    this.status = AudioEngineStatus.idle,
    this.position = Duration.zero,
    this.bufferedPosition = Duration.zero,
    this.duration,
    this.speed = 1.0,
    this.volume = 1.0,
    this.errorMessage,
  });

  final String? sourceId;
  final bool playing;
  final AudioEngineStatus status;
  final Duration position;
  final Duration bufferedPosition;
  final Duration? duration;
  final double speed;
  final double volume;
  final String? errorMessage;

  AudioEngineSnapshot copyWith({
    String? sourceId,
    bool? playing,
    AudioEngineStatus? status,
    Duration? position,
    Duration? bufferedPosition,
    Duration? duration,
    bool clearDuration = false,
    double? speed,
    double? volume,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AudioEngineSnapshot(
      sourceId: sourceId ?? this.sourceId,
      playing: playing ?? this.playing,
      status: status ?? this.status,
      position: position ?? this.position,
      bufferedPosition: bufferedPosition ?? this.bufferedPosition,
      duration: clearDuration ? null : (duration ?? this.duration),
      speed: speed ?? this.speed,
      volume: volume ?? this.volume,
      errorMessage:
          clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        sourceId,
        playing,
        status,
        position,
        bufferedPosition,
        duration,
        speed,
        volume,
        errorMessage,
      ];
}

/// Global audio engine abstraction backed in production by a single
/// `AudioService` + `just_audio` handler, and easily mocked in unit/widget tests.
abstract interface class WardAudioEngine {
  Stream<AudioEngineSnapshot> get snapshotStream;
  AudioEngineSnapshot get currentSnapshot;

  void setCallbacks({
    Future<void> Function()? onSkipToNext,
    Future<void> Function()? onSkipToPrevious,
    Future<void> Function()? onCompleted,
  });

  Future<void> setMediaSource({
    required String sourceId,
    required String title,
    required String artist,
    required String urlOrPath,
    required bool isLocalFile,
    Duration initialPosition = Duration.zero,
    bool autoplay = false,
    String focusChannel = 'quran',
    bool isLiveStream = false,
  });

  Future<void> updateMetadata({
    String? title,
    String? artist,
    Duration? duration,
  });

  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setSpeed(double speed);
  Future<void> setVolume(double volume);
  Future<void> dispose();
}
