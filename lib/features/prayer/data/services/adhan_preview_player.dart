import 'dart:async';

import 'package:just_audio/just_audio.dart';

import '../../../audio/domain/audio_focus_coordinator.dart';
import '../../domain/models/prayer_day.dart';

abstract interface class AdhanPreviewPlayer {
  Stream<bool> get playingStream;
  bool get isPlaying;
  Future<void> playVoice(String voiceId);
  Future<void> stop();
  Future<void> dispose();
}

/// Plays bundled <=22s Adhan/chime clips for in-app testing while coordinating
/// exclusive playback with the global Quran/Podcast audio channels.
class JustAudioAdhanPlayer implements AdhanPreviewPlayer {
  JustAudioAdhanPlayer({
    required this.focusCoordinator,
    AudioPlayer? player,
  }) : _player = player ?? AudioPlayer() {
    focusCoordinator.registerChannel('adhan', stop);
    _sub = _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _playingCtrl.add(false);
        _player.seek(Duration.zero);
        _player.pause();
      } else {
        _playingCtrl.add(state.playing);
      }
    });
  }

  final AudioFocusCoordinator focusCoordinator;
  final AudioPlayer _player;
  final StreamController<bool> _playingCtrl = StreamController<bool>.broadcast();
  StreamSubscription<PlayerState>? _sub;

  @override
  Stream<bool> get playingStream => _playingCtrl.stream;

  @override
  bool get isPlaying => _player.playing;

  @override
  Future<void> playVoice(String voiceId) async {
    await focusCoordinator.claimFocus('adhan');
    final voice = AdhanVoice.byId(voiceId);
    await _player.setAudioSource(AudioSource.asset(voice.assetPath));
    await _player.play();
  }

  @override
  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
    if (!_playingCtrl.isClosed) {
      _playingCtrl.add(false);
    }
  }

  @override
  Future<void> dispose() async {
    await _sub?.cancel();
    await _player.dispose();
    await _playingCtrl.close();
  }
}
