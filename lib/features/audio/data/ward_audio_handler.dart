import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/constants/app_strings.dart';
import '../domain/audio_focus_coordinator.dart';
import '../domain/ward_audio_engine.dart';

/// Single global `audio_service` + `just_audio` handler managing background
/// playback, lock-screen/notification controls, headset unplugging, and focus.
class WardAudioHandler extends BaseAudioHandler
    with SeekHandler
    implements WardAudioEngine {
  WardAudioHandler({required this.focusCoordinator}) {
    _initInternal();
  }

  final AudioFocusCoordinator focusCoordinator;
  final AudioPlayer _player = AudioPlayer();
  final StreamController<AudioEngineSnapshot> _snapshotController =
      StreamController<AudioEngineSnapshot>.broadcast();

  final List<StreamSubscription<dynamic>> _subscriptions = [];
  AudioEngineSnapshot _snapshot = const AudioEngineSnapshot();
  AudioSession? _session;
  bool _sessionConfigured = false;
  bool _wasPlayingBeforeInterruption = false;
  double _userVolume = 1.0;
  int _loadToken = 0;
  String _activeFocusChannel = 'quran';
  bool _isLiveStream = false;

  Future<void> Function()? _onSkipToNext;
  Future<void> Function()? _onSkipToPrevious;
  Future<void> Function()? _onCompleted;

  void _initInternal() {
    focusCoordinator.registerChannel('quran', () async {
      if (_activeFocusChannel == 'quran') {
        await pause();
      }
    });

    _subscriptions.add(
      _player.playbackEventStream.listen(_handlePlaybackEvent),
    );
    _subscriptions.add(
      _player.positionStream.listen((pos) {
        if (_snapshot.position == pos) return;
        _emitSnapshot(_snapshot.copyWith(position: pos));
      }),
    );
    _subscriptions.add(
      _player.bufferedPositionStream.listen((buf) {
        if (_snapshot.bufferedPosition == buf) return;
        _emitSnapshot(_snapshot.copyWith(bufferedPosition: buf));
      }),
    );
    _subscriptions.add(
      _player.durationStream.listen((dur) {
        if (_snapshot.duration == dur) return;
        _emitSnapshot(
          _snapshot.copyWith(duration: dur, clearDuration: dur == null),
        );
        final current = mediaItem.value;
        if (current != null &&
            !_isLiveStream &&
            dur != null &&
            dur > Duration.zero) {
          mediaItem.add(current.copyWith(duration: dur));
        }
      }),
    );
    _subscriptions.add(
      _player.playerStateStream.listen((state) {
        final mapped = _mapStatus(state.processingState);
        if (mapped == AudioEngineStatus.completed) {
          _emitSnapshot(
            _snapshot.copyWith(
              playing: false,
              status: AudioEngineStatus.completed,
            ),
          );
          unawaited(_onCompleted?.call());
        } else {
          _emitSnapshot(
            _snapshot.copyWith(
              playing: state.playing,
              status: mapped,
            ),
          );
        }
      }),
    );
  }

  Future<void> _ensureAudioSession() async {
    if (_sessionConfigured) return;
    _sessionConfigured = true;
    try {
      final session = await AudioSession.instance;
      _session = session;
      await session.configure(const AudioSessionConfiguration.music());
      _subscriptions.add(
        session.becomingNoisyEventStream.listen((_) {
          unawaited(pause());
        }),
      );
      _subscriptions.add(
        session.interruptionEventStream.listen((event) {
          if (event.begin) {
            switch (event.type) {
              case AudioInterruptionType.duck:
                unawaited(
                  _player.setVolume((_userVolume * 0.25).clamp(0.0, 1.0)),
                );
              case AudioInterruptionType.pause:
              case AudioInterruptionType.unknown:
                _wasPlayingBeforeInterruption = _player.playing;
                unawaited(pause());
            }
          } else {
            switch (event.type) {
              case AudioInterruptionType.duck:
                unawaited(_player.setVolume(_userVolume));
              case AudioInterruptionType.pause:
                if (_wasPlayingBeforeInterruption) {
                  _wasPlayingBeforeInterruption = false;
                  unawaited(play());
                }
              case AudioInterruptionType.unknown:
                _wasPlayingBeforeInterruption = false;
            }
          }
        }),
      );
    } catch (_) {
      // Safe fallback in headless/unsupported environments.
    }
  }

  @override
  Stream<AudioEngineSnapshot> get snapshotStream => _snapshotController.stream;

  @override
  AudioEngineSnapshot get currentSnapshot => _snapshot;

  @override
  void setCallbacks({
    Future<void> Function()? onSkipToNext,
    Future<void> Function()? onSkipToPrevious,
    Future<void> Function()? onCompleted,
  }) {
    _onSkipToNext = onSkipToNext;
    _onSkipToPrevious = onSkipToPrevious;
    _onCompleted = onCompleted;
  }

  @override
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
  }) async {
    final token = ++_loadToken;
    _activeFocusChannel = focusChannel;
    _isLiveStream = isLiveStream;
    await _ensureAudioSession();
    if (autoplay) {
      await focusCoordinator.claimFocus(focusChannel);
    }

    final item = MediaItem(
      id: sourceId,
      album: isLiveStream
          ? AppStrings.radioBroadcastAlbum
          : AppStrings.mushafHeaderTitle,
      title: title,
      artist: artist,
    );
    mediaItem.add(item);

    _emitSnapshot(
      _snapshot.copyWith(
        sourceId: sourceId,
        playing: false,
        status: AudioEngineStatus.loading,
        position: isLiveStream ? Duration.zero : initialPosition,
        bufferedPosition: Duration.zero,
        clearDuration: true,
        clearError: true,
      ),
    );

    try {
      await _player.pause();
      if (token != _loadToken) return;

      final audioSource = isLocalFile
          ? AudioSource.file(urlOrPath)
          : AudioSource.uri(Uri.parse(urlOrPath));

      final loadedDuration = await _player.setAudioSource(
        audioSource,
        initialPosition: (!isLiveStream && initialPosition > Duration.zero)
            ? initialPosition
            : null,
      );
      if (token != _loadToken) return;

      if (!isLiveStream && loadedDuration != null && loadedDuration > Duration.zero) {
        mediaItem.add(item.copyWith(duration: loadedDuration));
      }

      _emitSnapshot(
        _snapshot.copyWith(
          sourceId: sourceId,
          status: _mapStatus(_player.processingState),
          duration: isLiveStream ? null : loadedDuration,
          clearDuration: isLiveStream || loadedDuration == null,
          position: _player.position,
          clearError: true,
        ),
      );

      if (autoplay) {
        await play();
      }
    } on PlayerInterruptedException {
      // Expected when superseded by rapid Next/Prev/Reciter switching.
    } on PlayerException catch (e) {
      if (token != _loadToken) return;
      _emitSnapshot(
        _snapshot.copyWith(
          playing: false,
          status: AudioEngineStatus.error,
          errorMessage: e.message ?? AppStrings.playerError,
        ),
      );
    } on PlatformException catch (e) {
      if (token != _loadToken) return;
      _emitSnapshot(
        _snapshot.copyWith(
          playing: false,
          status: AudioEngineStatus.error,
          errorMessage: e.message ?? AppStrings.playerError,
        ),
      );
    } catch (_) {
      if (token != _loadToken) return;
      _emitSnapshot(
        _snapshot.copyWith(
          playing: false,
          status: AudioEngineStatus.error,
          errorMessage: AppStrings.playerError,
        ),
      );
    }
  }

  @override
  Future<void> updateMetadata({
    String? title,
    String? artist,
    Duration? duration,
  }) async {
    final current = mediaItem.value;
    if (current == null) return;
    mediaItem.add(
      current.copyWith(
        title: title ?? current.title,
        artist: artist ?? current.artist,
        duration: duration ?? current.duration,
      ),
    );
  }

  @override
  Future<void> play() async {
    await _ensureAudioSession();
    await focusCoordinator.claimFocus(_activeFocusChannel);
    try {
      await _session?.setActive(true);
    } catch (_) {}
    try {
      await _player.play();
    } on PlayerInterruptedException {
      // Safely ignore superseded play call.
    } catch (_) {
      _emitSnapshot(
        _snapshot.copyWith(
          playing: false,
          status: AudioEngineStatus.error,
          errorMessage: AppStrings.playerError,
        ),
      );
    }
  }

  @override
  Future<void> pause() async {
    _wasPlayingBeforeInterruption = false;
    try {
      await _player.pause();
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    _wasPlayingBeforeInterruption = false;
    try {
      await _player.stop();
      await _session?.setActive(false);
    } catch (_) {}
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) async {
    final target = position < Duration.zero ? Duration.zero : position;
    try {
      await _player.seek(target);
      _emitSnapshot(_snapshot.copyWith(position: target));
    } catch (_) {}
  }

  @override
  Future<void> setSpeed(double speed) async {
    final clamped = speed.clamp(0.5, 2.0);
    await _player.setSpeed(clamped);
    _emitSnapshot(_snapshot.copyWith(speed: clamped));
  }

  @override
  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    _userVolume = clamped;
    await _player.setVolume(clamped);
    _emitSnapshot(_snapshot.copyWith(volume: clamped));
  }

  @override
  Future<void> fastForward() =>
      seek(_player.position + const Duration(seconds: 10));

  @override
  Future<void> rewind() =>
      seek(_player.position - const Duration(seconds: 10));

  @override
  Future<void> skipToNext() async {
    await _onSkipToNext?.call();
  }

  @override
  Future<void> skipToPrevious() async {
    await _onSkipToPrevious?.call();
  }

  void _handlePlaybackEvent(PlaybackEvent event) {
    final playing = _player.playing;
    final controls = _isLiveStream
        ? [
            MediaControl.skipToPrevious,
            if (playing) MediaControl.pause else MediaControl.play,
            MediaControl.stop,
            MediaControl.skipToNext,
          ]
        : [
            MediaControl.skipToPrevious,
            MediaControl.rewind,
            if (playing) MediaControl.pause else MediaControl.play,
            MediaControl.fastForward,
            MediaControl.skipToNext,
          ];
    final systemActions = _isLiveStream
        ? const {
            MediaAction.skipToNext,
            MediaAction.skipToPrevious,
            MediaAction.play,
            MediaAction.pause,
            MediaAction.stop,
          }
        : const {
            MediaAction.seek,
            MediaAction.seekForward,
            MediaAction.seekBackward,
            MediaAction.fastForward,
            MediaAction.rewind,
            MediaAction.skipToNext,
            MediaAction.skipToPrevious,
            MediaAction.play,
            MediaAction.pause,
            MediaAction.stop,
          };

    playbackState.add(
      playbackState.value.copyWith(
        controls: controls,
        systemActions: systemActions,
        androidCompactActionIndices:
            _isLiveStream ? const [0, 1, 2] : const [0, 2, 4],
        processingState: _mapAudioServiceState(_player.processingState),
        playing: playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        queueIndex: event.currentIndex,
      ),
    );
  }

  AudioProcessingState _mapAudioServiceState(ProcessingState state) {
    return switch (state) {
      ProcessingState.idle => AudioProcessingState.idle,
      ProcessingState.loading => AudioProcessingState.loading,
      ProcessingState.buffering => AudioProcessingState.buffering,
      ProcessingState.ready => AudioProcessingState.ready,
      ProcessingState.completed => AudioProcessingState.completed,
    };
  }

  AudioEngineStatus _mapStatus(ProcessingState state) {
    return switch (state) {
      ProcessingState.idle => AudioEngineStatus.idle,
      ProcessingState.loading => AudioEngineStatus.loading,
      ProcessingState.buffering => AudioEngineStatus.buffering,
      ProcessingState.ready => AudioEngineStatus.ready,
      ProcessingState.completed => AudioEngineStatus.completed,
    };
  }

  void _emitSnapshot(AudioEngineSnapshot next) {
    _snapshot = next;
    if (!_snapshotController.isClosed) {
      _snapshotController.add(next);
    }
  }

  @override
  Future<void> dispose() async {
    focusCoordinator.unregisterChannel('quran');
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    _subscriptions.clear();
    await _player.dispose();
    await _snapshotController.close();
  }
}
