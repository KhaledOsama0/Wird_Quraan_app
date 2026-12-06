import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/data/static_data_loader.dart';
import '../../../../core/data/static_models.dart';
import '../../../../core/utils/result.dart';
import '../../../audio/domain/audio_focus_coordinator.dart';
import '../../../audio/domain/ward_audio_engine.dart';
import '../../domain/models/radio_station.dart';
import '../../domain/repositories/radio_repository.dart';
import 'podcasts_radio_state.dart';

/// Global controller for curated Podcasts and live MP3Quran Radio streams.
/// Plays radio through the single global [WardAudioEngine] (`WardAudioHandler`)
/// and coordinates mutual exclusion with Quran & Adhan playback.
class PodcastsRadioCubit extends Cubit<PodcastsRadioState> {
  PodcastsRadioCubit({
    required this.staticDataLoader,
    required this.radioRepository,
    required this.engine,
    required this.focusCoordinator,
  }) : super(const PodcastsRadioState()) {
    focusCoordinator.registerChannel('podcast', _onFocusLost);
    _engineSub = engine.snapshotStream.listen(_onEngineSnapshot);
  }

  final StaticDataLoader staticDataLoader;
  final RadioRepository radioRepository;
  final WardAudioEngine engine;
  final AudioFocusCoordinator focusCoordinator;

  StreamSubscription<AudioEngineSnapshot>? _engineSub;
  bool _initialized = false;
  int _streamRequestId = 0;

  Future<void> ensureInitialized() async {
    if (!_initialized) {
      await init();
    } else if (state.directoryStatus == RadioDirectoryStatus.error) {
      await loadRadios();
    }
  }

  Future<void> init() async {
    _initialized = true;
    await Future.wait([
      _loadPodcasts(),
      loadRadios(),
    ]);
  }

  Future<void> _loadPodcasts() async {
    try {
      final list = await staticDataLoader.loadPodcasts();
      if (isClosed) return;
      emit(state.copyWith(podcastsLoading: false, podcasts: list));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(podcastsLoading: false, podcasts: const <PodcastItem>[]));
    }
  }

  Future<void> loadRadios({bool forceRefresh = false}) async {
    emit(
      state.copyWith(
        directoryStatus: RadioDirectoryStatus.loading,
        clearDirectoryError: true,
      ),
    );
    final res = await radioRepository.getRadios(forceRefresh: forceRefresh);
    if (isClosed) return;
    switch (res) {
      case Success<List<RadioStation>>(:final data):
        emit(
          state.copyWith(
            directoryStatus: RadioDirectoryStatus.loaded,
            stations: data,
            clearDirectoryError: true,
          ),
        );
      case Failure<List<RadioStation>>(:final message):
        emit(
          state.copyWith(
            directoryStatus: RadioDirectoryStatus.error,
            directoryErrorMessage: message,
          ),
        );
    }
  }

  Future<void> selectRadio(RadioStation station) async {
    if (station.url.isEmpty) return;
    final req = ++_streamRequestId;

    await focusCoordinator.claimFocus('podcast');
    if (isClosed || req != _streamRequestId) return;

    _bindRadioCallbacks();
    emit(
      state.copyWith(
        selectedStation: station,
        streamStatus: RadioStreamStatus.loading,
        statusText: 'جارٍ الاتصال ببث: ${station.name}...',
        clearStreamError: true,
      ),
    );

    await engine.setMediaSource(
      sourceId: station.engineSourceId,
      title: station.name,
      artist: AppStrings.radioLiveLabel,
      urlOrPath: station.url,
      isLocalFile: false,
      initialPosition: Duration.zero,
      autoplay: true,
      focusChannel: 'podcast',
      isLiveStream: true,
    );
  }

  Future<void> togglePlayback() async {
    final station = state.selectedStation;
    if (station == null) return;

    if (state.isPlaying) {
      await engine.pause();
      if (!isClosed) {
        emit(
          state.copyWith(
            streamStatus: RadioStreamStatus.paused,
            statusText: 'تم إيقاف البث مؤقتًا: ${station.name}',
          ),
        );
      }
      return;
    }

    final req = ++_streamRequestId;
    await focusCoordinator.claimFocus('podcast');
    if (isClosed || req != _streamRequestId) return;
    _bindRadioCallbacks();

    final currentSnap = engine.currentSnapshot;
    final engineAlreadyHasStation =
        currentSnap.sourceId == station.engineSourceId &&
            currentSnap.status != AudioEngineStatus.error &&
            currentSnap.status != AudioEngineStatus.idle;

    if (engineAlreadyHasStation) {
      emit(
        state.copyWith(
          streamStatus: RadioStreamStatus.loading,
          statusText: 'جارٍ الاتصال ببث: ${station.name}...',
          clearStreamError: true,
        ),
      );
      await engine.play();
    } else {
      await selectRadio(station);
    }
  }

  Future<void> stopRadio() async {
    ++_streamRequestId;
    if (engine.currentSnapshot.sourceId?.startsWith('radio:') ?? false) {
      await engine.stop();
    }
    if (!isClosed) {
      emit(
        state.copyWith(
          streamStatus: RadioStreamStatus.stopped,
          statusText: AppStrings.radioStoppedStatus,
          clearStreamError: true,
        ),
      );
    }
  }

  Future<void> retryStream() async {
    final station = state.selectedStation;
    if (station != null) {
      await selectRadio(station);
    } else {
      await loadRadios(forceRefresh: true);
    }
  }

  Future<void> nextStation() => _stepStation(1);

  Future<void> previousStation() => _stepStation(-1);

  Future<void> _stepStation(int delta) async {
    final list = state.stations;
    if (list.isEmpty) return;
    final current = state.selectedStation;
    final idx =
        current == null ? -1 : list.indexWhere((s) => s.url == current.url);
    final nextIdx =
        idx == -1 ? 0 : (idx + delta + list.length) % list.length;
    await selectRadio(list[nextIdx]);
  }

  void _bindRadioCallbacks() {
    engine.setCallbacks(
      onSkipToNext: state.stations.length > 1 ? nextStation : null,
      onSkipToPrevious: state.stations.length > 1 ? previousStation : null,
      onCompleted: null,
    );
  }

  Future<void> _onFocusLost() async {
    ++_streamRequestId;
    final snap = engine.currentSnapshot;
    final isRadioOwned = snap.sourceId?.startsWith('radio:') ?? false;
    if (isRadioOwned &&
        (snap.playing ||
            snap.status == AudioEngineStatus.loading ||
            snap.status == AudioEngineStatus.buffering)) {
      await engine.pause();
    }
    if (!isClosed &&
        (state.streamStatus == RadioStreamStatus.playing ||
            state.streamStatus == RadioStreamStatus.loading ||
            state.streamStatus == RadioStreamStatus.paused)) {
      emit(
        state.copyWith(
          streamStatus: RadioStreamStatus.stopped,
          statusText: AppStrings.radioStoppedStatus,
          clearStreamError: true,
        ),
      );
    }
  }

  void _onEngineSnapshot(AudioEngineSnapshot snap) {
    if (isClosed) return;
    final sourceId = snap.sourceId;
    final isRadioSource = sourceId != null && sourceId.startsWith('radio:');

    if (!isRadioSource) {
      if (state.streamStatus == RadioStreamStatus.playing ||
          state.streamStatus == RadioStreamStatus.loading ||
          state.streamStatus == RadioStreamStatus.paused) {
        emit(
          state.copyWith(
            streamStatus: RadioStreamStatus.stopped,
            statusText: AppStrings.radioStoppedStatus,
            clearStreamError: true,
          ),
        );
      }
      return;
    }

    final station = state.selectedStation;
    if (station == null || sourceId != station.engineSourceId) {
      return;
    }

    switch (snap.status) {
      case AudioEngineStatus.error:
        emit(
          state.copyWith(
            streamStatus: RadioStreamStatus.error,
            statusText: AppStrings.radioStreamError,
            streamErrorMessage: snap.errorMessage ?? AppStrings.radioStreamError,
          ),
        );
      case AudioEngineStatus.loading || AudioEngineStatus.buffering:
        emit(
          state.copyWith(
            streamStatus: RadioStreamStatus.loading,
            statusText: 'جارٍ الاتصال ببث: ${station.name}...',
            clearStreamError: true,
          ),
        );
      case AudioEngineStatus.ready:
        if (snap.playing) {
          emit(
            state.copyWith(
              streamStatus: RadioStreamStatus.playing,
              statusText: 'يُبث الآن مباشرًا: ${station.name}',
              clearStreamError: true,
            ),
          );
        } else if (state.streamStatus != RadioStreamStatus.stopped) {
          emit(
            state.copyWith(
              streamStatus: RadioStreamStatus.paused,
              statusText: 'تم إيقاف البث مؤقتًا: ${station.name}',
              clearStreamError: true,
            ),
          );
        }
      case AudioEngineStatus.idle || AudioEngineStatus.completed:
        if (!snap.playing &&
            (state.streamStatus == RadioStreamStatus.playing ||
                state.streamStatus == RadioStreamStatus.paused ||
                state.streamStatus == RadioStreamStatus.loading)) {
          emit(
            state.copyWith(
              streamStatus: RadioStreamStatus.stopped,
              statusText: AppStrings.radioStoppedStatus,
              clearStreamError: true,
            ),
          );
        }
    }
  }

  @override
  Future<void> close() async {
    focusCoordinator.unregisterChannel('podcast');
    await _engineSub?.cancel();
    return super.close();
  }
}
