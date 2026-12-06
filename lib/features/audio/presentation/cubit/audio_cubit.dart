import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/utils/result.dart';
import '../../../quran/domain/models/ayah_timing.dart';
import '../../../quran/domain/models/reciter.dart';
import '../../../quran/domain/models/surah.dart';
import '../../../quran/domain/repositories/quran_repository.dart';
import '../../../quran/domain/repositories/timings_repository.dart';
import '../../data/audio_downloads_repository.dart';
import '../../domain/audio_focus_coordinator.dart';
import '../../domain/models/downloaded_audio_item.dart';
import '../../domain/ward_audio_engine.dart';
import 'audio_state.dart';

/// Global recitation playback, timing synchronization, reciter switching,
/// ayah repeat, and offline download controller.
class AudioCubit extends Cubit<AudioState> {
  AudioCubit({
    required this.engine,
    required this.timingsRepository,
    required this.quranRepository,
    required this.downloadsRepository,
    required this.prefsService,
    this.focusCoordinator,
  }) : super(
          AudioState(
            reciterId: Reciter.byId(prefsService.getReciter()).id,
            surahNumber:
                (prefsService.getLastRead()?.surah ?? 1).clamp(1, 114),
            downloads: downloadsRepository.currentSnapshot,
          ),
        ) {
    focusCoordinator?.registerChannel('quran', _onFocusLost);
    _bindEngine();
    _bindDownloads();
  }

  final WardAudioEngine engine;
  final TimingsRepository timingsRepository;
  final QuranRepository quranRepository;
  final AudioDownloadsRepository downloadsRepository;
  final PrefsService prefsService;
  final AudioFocusCoordinator? focusCoordinator;

  StreamSubscription<AudioEngineSnapshot>? _engineSub;
  StreamSubscription<AudioDownloadsSnapshot>? _downloadsSub;

  int _sourceRequestId = 0;
  int _timingRequestId = 0;
  int _noticeSeq = 0;
  late int _targetSurahNumber = state.surahNumber;
  String? _loadedSourceKey;
  Duration _pendingInitialPosition = Duration.zero;
  DateTime _lastLoopSeekAt = DateTime.fromMillisecondsSinceEpoch(0);
  List<Surah>? _surahCatalog;

  void _bindEngine() {
    engine.setCallbacks(
      onSkipToNext: () => moveSurah(1, autoplay: true),
      onSkipToPrevious: () => moveSurah(-1, autoplay: true),
      onCompleted: _handleTrackCompleted,
    );
    _engineSub = engine.snapshotStream.listen(_onEngineSnapshot);
  }

  void _bindDownloads() {
    _downloadsSub = downloadsRepository.stream.listen((snap) {
      if (!isClosed) {
        emit(state.copyWith(downloads: snap));
      }
    });
  }

  /// Loads persisted initial catalog, downloads list, and timings for the current surah.
  Future<void> init() async {
    await downloadsRepository.refreshList();
    final surahName = await _resolveSurahName(state.surahNumber);
    if (isClosed) return;
    emit(
      state.copyWith(
        surahName: surahName,
        downloads: downloadsRepository.currentSnapshot,
      ),
    );
    await _prepareTimings(state.reciterId, state.surahNumber);
  }

  Future<String> _resolveSurahName(int surahNumber) async {
    _surahCatalog ??= switch (await quranRepository.getSurahList()) {
      Success<List<Surah>>(:final data) => data,
      Failure<List<Surah>>() => null,
    };
    final match = _surahCatalog?.where((s) => s.number == surahNumber);
    if (match != null && match.isNotEmpty) {
      return match.first.name;
    }
    return 'سورة ${arNum(surahNumber)}';
  }

  /// Selects [surahNumber] for playback. If [autoplay] is false and nothing was
  /// playing, avoids opening remote network streams prematurely (`preload="none"`).
  Future<void> selectSurah(
    int surahNumber, {
    String? surahName,
    bool autoplay = false,
    Duration? explicitStartTime,
    bool preservePosition = false,
    bool skipTimingFetch = false,
    int? initialAyah,
  }) async {
    final targetSurah = surahNumber.clamp(1, 114);
    _targetSurahNumber = targetSurah;
    final req = ++_sourceRequestId;
    final resolvedName = surahName ?? await _resolveSurahName(targetSurah);
    if (isClosed || req != _sourceRequestId) return;

    final startPos = explicitStartTime ??
        (preservePosition ? state.position : Duration.zero);
    _pendingInitialPosition = startPos;

    if (!skipTimingFetch) {
      emit(
        state.copyWith(
          surahNumber: targetSurah,
          surahName: resolvedName,
          position: startPos,
          clearTimings: true,
          currentAyah: initialAyah,
          clearCurrentAyah: initialAyah == null,
          repeatAyahDone: 0,
          clearEngineDuration: !preservePosition && explicitStartTime == null,
          statusText: autoplay
              ? AppStrings.playerConnecting
              : '${AppStrings.playerReadyPrompt} ($resolvedName)',
        ),
      );
    } else {
      emit(
        state.copyWith(
          surahNumber: targetSurah,
          surahName: resolvedName,
          position: startPos,
          currentAyah: initialAyah,
          clearCurrentAyah: initialAyah == null,
          repeatAyahDone: 0,
        ),
      );
    }

    if (!autoplay) {
      final isRadioActive =
          engine.currentSnapshot.sourceId?.startsWith('radio:') ?? false;
      if (!isRadioActive) {
        await engine.pause();
      }
      _loadedSourceKey = null;
      if (!skipTimingFetch) {
        await _prepareTimings(state.reciterId, targetSurah);
      }
      return;
    }

    if (!skipTimingFetch) {
      unawaited(_prepareTimings(state.reciterId, targetSurah));
    }
    await _loadAndPlayCurrentSource(
      req: req,
      startPosition: startPos,
      autoplay: true,
    );
  }

  /// Plays [surahNumber] starting from [ayahNumber] if timing rows exist.
  Future<void> playFromAyah(
    int surahNumber,
    int ayahNumber, {
    String? surahName,
  }) async {
    final targetSurah = surahNumber.clamp(1, 114);
    if (targetSurah != state.surahNumber || state.timings == null) {
      final resolvedName = surahName ?? await _resolveSurahName(targetSurah);
      if (isClosed) return;
      emit(
        state.copyWith(
          surahNumber: targetSurah,
          surahName: resolvedName,
          clearTimings: targetSurah != state.surahNumber,
          clearCurrentAyah: true,
          repeatAyahDone: 0,
        ),
      );
      _loadedSourceKey = null;
      await _prepareTimings(state.reciterId, targetSurah);
      if (isClosed) return;
    }

    final rows = state.timingRows;
    final match = rows.where((r) => r.ayah == ayahNumber).toList();
    if (match.isEmpty) {
      _emitNotice(AppStrings.playerNoAyahTiming);
      return;
    }

    final row = match.first;
    final targetPos = Duration(milliseconds: (row.startSeconds * 1000).round());
    _pendingInitialPosition = targetPos;
    emit(
      state.copyWith(
        currentAyah: row.ayah,
        repeatAyahDone: 0,
        position: targetPos,
        floatingDismissed: false,
      ),
    );

    if (_loadedSourceKey == _desiredSourceKey()) {
      await engine.seek(targetPos);
      if (!state.playing) {
        await engine.play();
      }
    } else {
      await _loadAndPlayCurrentSource(
        req: ++_sourceRequestId,
        startPosition: targetPos,
        autoplay: true,
      );
    }
  }

  Future<void> togglePlayback() async {
    if (state.playing) {
      await engine.pause();
      emit(state.copyWith(statusText: AppStrings.playerPausedStatus));
      return;
    }

    emit(
      state.copyWith(
        floatingDismissed: false,
        statusText: AppStrings.playerConnecting,
      ),
    );

    final desired = _desiredSourceKey();
    final engineOwnsSurah = _loadedSourceKey == desired &&
        (engine.currentSnapshot.sourceId == null ||
            engine.currentSnapshot.sourceId == desired);
    if (!engineOwnsSurah || state.status == AudioEngineStatus.error) {
      await _loadAndPlayCurrentSource(
        req: ++_sourceRequestId,
        startPosition: _pendingInitialPosition > Duration.zero
            ? _pendingInitialPosition
            : state.position,
        autoplay: true,
      );
      if (!state.hasTimings) {
        unawaited(_prepareTimings(state.reciterId, state.surahNumber));
      }
    } else {
      await focusCoordinator?.claimFocus('quran');
      _bindQuranEngineCallbacks();
      await engine.play();
    }
  }

  Future<void> moveSurah(int step, {bool? autoplay}) async {
    final nextSurah = ((_targetSurahNumber - 1 + step + 114) % 114) + 1;
    await selectSurah(
      nextSurah,
      autoplay: autoplay ?? state.playing,
    );
  }

  Future<void> moveAyah(int step) async {
    final rows = state.timingRows;
    if (rows.isEmpty) {
      _emitNotice(AppStrings.playerNoTimings);
      return;
    }

    final sec = state.position.inMilliseconds / 1000.0;
    var index = rows.indexWhere((r) => sec >= r.startSeconds && sec < r.endSeconds);
    if (index == -1 && state.currentAyah != null) {
      index = rows.indexWhere((r) => r.ayah == state.currentAyah);
    }
    if (index == -1) {
      if (step > 0) {
        final upcoming = rows.indexWhere((r) => r.startSeconds >= sec);
        index = upcoming == -1 ? rows.length - 1 : upcoming - 1;
      } else {
        index = 0;
      }
    }

    final targetIndex = index + step;
    if (targetIndex < 0 || targetIndex >= rows.length) {
      _emitNotice(step > 0 ? AppStrings.playerLastAyah : AppStrings.playerFirstAyah);
      return;
    }

    final next = rows[targetIndex];
    final targetPos = Duration(milliseconds: (next.startSeconds * 1000).round());
    _pendingInitialPosition = targetPos;
    _lastLoopSeekAt = DateTime.now();
    emit(
      state.copyWith(
        currentAyah: next.ayah,
        repeatAyahDone: 0,
        position: targetPos,
      ),
    );

    if (_loadedSourceKey == _desiredSourceKey()) {
      await engine.seek(targetPos);
      if (!state.playing) {
        await engine.play();
      }
    } else {
      await _loadAndPlayCurrentSource(
        req: ++_sourceRequestId,
        startPosition: targetPos,
        autoplay: true,
      );
    }
  }

  /// Switches the reciter while keeping the same ayah if timings exist for both,
  /// otherwise restarting silently from `Duration.zero`.
  Future<void> changeReciter(
    String reciterId, {
    int? fallbackAyah,
  }) async {
    final reciter = Reciter.byId(reciterId);
    final wasPlaying = state.playing;
    final posSec = state.position.inMilliseconds / 1000.0;
    final oldAyah = state.timings?.rowAt(posSec)?.ayah ??
        state.currentAyah ??
        fallbackAyah;

    await prefsService.setReciter(reciter.id);
    if (isClosed) return;

    final req = ++_sourceRequestId;
    final timingReq = ++_timingRequestId;
    emit(
      state.copyWith(
        reciterId: reciter.id,
        statusText: 'جارٍ تغيير القارئ إلى ${reciter.name}...',
        repeatAyahDone: 0,
      ),
    );
    await engine.pause();
    _loadedSourceKey = null;

    final timingsRes = await timingsRepository.getSurahTimings(
      reciter.id,
      state.surahNumber,
    );
    if (isClosed || timingReq != _timingRequestId || req != _sourceRequestId) {
      return;
    }

    final SurahTimings? targetTimings = switch (timingsRes) {
      Success<SurahTimings?>(:final data) => data,
      Failure<SurahTimings?>() => null,
    };

    AyahTiming? targetRow;
    if (oldAyah != null && targetTimings != null) {
      for (final r in targetTimings.rows) {
        if (r.ayah == oldAyah) {
          targetRow = r;
          break;
        }
      }
    }

    final startPos = targetRow != null
        ? Duration(milliseconds: (targetRow.startSeconds * 1000).round())
        : Duration.zero;
    _pendingInitialPosition = startPos;

    emit(
      state.copyWith(
        timings: targetTimings,
        clearTimings: targetTimings == null,
        currentAyah: targetRow?.ayah,
        clearCurrentAyah: targetRow == null,
        position: startPos,
        statusText: wasPlaying
            ? '${AppStrings.playerPlayingStatus} ${state.surahName} بصوت ${reciter.name}'
            : 'تم اختيار ${reciter.name}؛ اضغط تشغيل للاستماع.',
      ),
    );

    if (targetRow != null && oldAyah != null) {
      _emitNotice(
        'تم تغيير القارئ إلى ${reciter.name} والانتقال إلى الآية ${arNum(oldAyah)}.',
      );
    }

    if (wasPlaying) {
      await _loadAndPlayCurrentSource(
        req: req,
        startPosition: startPos,
        autoplay: true,
      );
    }
  }

  Future<void> seekTo(Duration position) async {
    final maxDur = state.effectiveDuration;
    final clamped = maxDur != null && position > maxDur
        ? maxDur
        : (position < Duration.zero ? Duration.zero : position);
    _pendingInitialPosition = clamped;
    _lastLoopSeekAt = DateTime.now();

    final sec = clamped.inMilliseconds / 1000.0;
    final row = state.timings?.rowAt(sec);
    emit(
      state.copyWith(
        position: clamped,
        currentAyah: row?.ayah ?? state.currentAyah,
        repeatAyahDone: 0,
      ),
    );
    if (_loadedSourceKey == _desiredSourceKey()) {
      await engine.seek(clamped);
    }
  }

  Future<void> seekToRatio(double ratio) async {
    final dur = state.effectiveDuration;
    if (dur == null || dur <= Duration.zero) return;
    final ms = (dur.inMilliseconds * ratio.clamp(0.0, 1.0)).round();
    await seekTo(Duration(milliseconds: ms));
  }

  Future<void> seekBySeconds(int deltaSeconds) =>
      seekTo(state.position + Duration(seconds: deltaSeconds));

  Future<void> setSpeed(double speed) async {
    await engine.setSpeed(speed);
    emit(state.copyWith(speed: speed));
  }

  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    await engine.setVolume(clamped);
    emit(state.copyWith(volume: clamped));
  }

  void toggleRepeatSurah() {
    emit(state.copyWith(repeatSurah: !state.repeatSurah));
  }

  void setRepeatAyah({bool? enabled, int? count}) {
    final nextCount = (count ?? state.repeatAyahCount).clamp(1, 10);
    final nextEnabled = enabled ?? state.repeatAyahEnabled;
    emit(
      state.copyWith(
        repeatAyahEnabled: nextEnabled,
        repeatAyahCount: nextCount,
        repeatAyahDone: 0,
      ),
    );
  }

  void setFloatingDismissed(bool dismissed) {
    if (state.floatingDismissed == dismissed) return;
    emit(state.copyWith(floatingDismissed: dismissed));
  }

  Future<void> downloadCurrentSurah() =>
      downloadSurah(state.reciterId, state.surahNumber);

  Future<void> downloadSurah(String reciterId, int surahNumber) async {
    _emitNotice(AppStrings.downloadStartedToast);
    final res = await downloadsRepository.downloadSurah(reciterId, surahNumber);
    if (isClosed) return;
    emit(state.copyWith(downloads: downloadsRepository.currentSnapshot));
    switch (res) {
      case Success<DownloadedAudioItem>():
        _emitNotice(AppStrings.downloadCompletedToast);
      case Failure<DownloadedAudioItem>(:final message):
        _emitNotice(message);
    }
  }

  void cancelDownload(String reciterId, int surahNumber) {
    downloadsRepository.cancelDownload(reciterId, surahNumber);
  }

  Future<void> deleteDownload(String reciterId, int surahNumber) async {
    await downloadsRepository.deleteDownload(reciterId, surahNumber);
    if (isClosed) return;
    emit(state.copyWith(downloads: downloadsRepository.currentSnapshot));
    _emitNotice(AppStrings.downloadDeletedToast);
  }

  Future<void> playOfflineItem(DownloadedAudioItem item) async {
    final reciter = Reciter.byId(item.reciterId);
    await prefsService.setReciter(reciter.id);
    if (isClosed) return;
    emit(state.copyWith(reciterId: reciter.id));
    await selectSurah(item.surahNumber, autoplay: true);
  }

  String _desiredSourceKey() {
    final local = downloadsRepository.currentSnapshot
        .isDownloaded(state.reciterId, state.surahNumber);
    return '${state.reciterId}:${state.surahNumber}:${local ? "local" : "remote"}';
  }

  Future<void> _onFocusLost() async {
    ++_sourceRequestId;
    _loadedSourceKey = null;
    final snap = engine.currentSnapshot;
    final isRadioOwned = snap.sourceId?.startsWith('radio:') ?? false;
    if (!isRadioOwned &&
        (snap.playing ||
            snap.status == AudioEngineStatus.loading ||
            snap.status == AudioEngineStatus.buffering)) {
      await engine.pause();
    }
    if (!isClosed &&
        (state.playing ||
            state.status == AudioEngineStatus.loading ||
            state.status == AudioEngineStatus.buffering)) {
      emit(
        state.copyWith(
          playing: false,
          status: AudioEngineStatus.idle,
          statusText: AppStrings.playerPausedStatus,
        ),
      );
    }
  }

  void _bindQuranEngineCallbacks() {
    engine.setCallbacks(
      onSkipToNext: () => moveSurah(1, autoplay: true),
      onSkipToPrevious: () => moveSurah(-1, autoplay: true),
      onCompleted: _handleTrackCompleted,
    );
  }

  Future<void> _loadAndPlayCurrentSource({
    required int req,
    required Duration startPosition,
    required bool autoplay,
  }) async {
    final reciter = state.reciter;
    final surahNum = state.surahNumber;
    final surahName = state.surahName;
    final localPath = await downloadsRepository.resolveLocalAudioPath(
      reciter.id,
      surahNum,
    );
    if (isClosed || req != _sourceRequestId) return;

    await focusCoordinator?.claimFocus('quran');
    if (isClosed || req != _sourceRequestId) return;
    _bindQuranEngineCallbacks();

    final isLocal = localPath != null;
    final sourceUrl = isLocal ? localPath : reciter.surahAudioUrl(surahNum);
    final sourceKey = '${reciter.id}:$surahNum:${isLocal ? "local" : "remote"}';
    _loadedSourceKey = sourceKey;

    emit(
      state.copyWith(
        isPlayingLocalFile: isLocal,
        statusText: isLocal
            ? AppStrings.playerOfflinePlaying
            : AppStrings.playerConnecting,
      ),
    );

    await engine.setMediaSource(
      sourceId: sourceKey,
      title: surahName,
      artist: reciter.name,
      urlOrPath: sourceUrl,
      isLocalFile: isLocal,
      initialPosition: startPosition,
      autoplay: autoplay,
      focusChannel: 'quran',
      isLiveStream: false,
    );
    if (isClosed || req != _sourceRequestId) return;

    final effDur = state.effectiveDuration;
    if (effDur != null) {
      await engine.updateMetadata(duration: effDur);
    }
  }

  Future<void> _prepareTimings(String reciterId, int surahNumber) async {
    final token = ++_timingRequestId;
    final res = await timingsRepository.getSurahTimings(reciterId, surahNumber);
    if (isClosed || token != _timingRequestId) return;

    final timings = switch (res) {
      Success<SurahTimings?>(:final data) => data,
      Failure<SurahTimings?>() => null,
    };

    if (timings == null) {
      emit(state.copyWith(clearTimings: true, clearCurrentAyah: true));
      return;
    }

    final sec = state.position.inMilliseconds / 1000.0;
    final activeAyah = timings.rowAt(sec)?.ayah ?? state.currentAyah;
    emit(state.copyWith(timings: timings, currentAyah: activeAyah));

    final effDur = state.effectiveDuration;
    if (effDur != null) {
      await engine.updateMetadata(duration: effDur);
    }
  }

  void _onEngineSnapshot(AudioEngineSnapshot snap) {
    if (isClosed) return;

    // Ignore engine events belonging to live radio streams.
    if (snap.sourceId != null && snap.sourceId!.startsWith('radio:')) {
      if (_loadedSourceKey != null || state.playing) {
        _loadedSourceKey = null;
        emit(
          state.copyWith(
            playing: false,
            status: AudioEngineStatus.idle,
            statusText: AppStrings.playerPausedStatus,
          ),
        );
      }
      return;
    }

    final posSec = snap.position.inMilliseconds / 1000.0;
    final rows = state.timingRows;
    final active = rows.isNotEmpty ? state.timings?.rowAt(posSec) : null;
    final previous = state.currentAyah != null && rows.isNotEmpty
        ? _findRowByAyah(rows, state.currentAyah!)
        : null;

    var nextAyah = state.currentAyah;
    var nextRepeatDone = state.repeatAyahDone;
    final canLoopSeek =
        DateTime.now().difference(_lastLoopSeekAt) > const Duration(milliseconds: 450);

    // Ported from app.js lines 1854-1873: Ayah loop repeat N times.
    if (snap.playing &&
        canLoopSeek &&
        state.repeatAyahEnabled &&
        previous != null &&
        nextRepeatDone < state.repeatAyahCount) {
      final crossedNext = active != null &&
          active.ayah != previous.ayah &&
          posSec >= previous.endSeconds &&
          (posSec - previous.endSeconds) < 1.0;
      final nearEnd =
          active != null && active.ayah == previous.ayah && posSec >= active.endSeconds - 0.12;

      if (crossedNext || nearEnd) {
        _lastLoopSeekAt = DateTime.now();
        final repeatTarget =
            Duration(milliseconds: (previous.startSeconds * 1000).round());
        emit(
          state.copyWith(
            repeatAyahDone: nextRepeatDone + 1,
            position: repeatTarget,
          ),
        );
        unawaited(engine.seek(repeatTarget));
        return;
      }
    }

    if (active != null && active.ayah != nextAyah) {
      nextAyah = active.ayah;
      nextRepeatDone = 0;
    }

    final nextStatusText = switch (snap.status) {
      AudioEngineStatus.error => snap.errorMessage ?? AppStrings.playerError,
      AudioEngineStatus.loading || AudioEngineStatus.buffering =>
        AppStrings.playerConnecting,
      AudioEngineStatus.ready when snap.playing => state.isPlayingLocalFile
          ? AppStrings.playerOfflinePlaying
          : '${AppStrings.playerPlayingStatus} ${state.surahName} بصوت ${state.reciter.name}',
      AudioEngineStatus.ready when !snap.playing && _loadedSourceKey != null =>
        AppStrings.playerPausedStatus,
      _ => state.statusText,
    };

    emit(
      state.copyWith(
        playing: snap.playing,
        status: snap.status,
        position: snap.position,
        bufferedPosition: snap.bufferedPosition,
        engineDuration: snap.duration,
        clearEngineDuration: snap.duration == null,
        speed: snap.speed,
        volume: snap.volume,
        currentAyah: nextAyah,
        clearCurrentAyah: nextAyah == null,
        repeatAyahDone: nextRepeatDone,
        statusText: nextStatusText,
      ),
    );
  }

  Future<void> _handleTrackCompleted() async {
    if (isClosed) return;

    final rows = state.timingRows;
    final lastRow = rows.isNotEmpty ? rows.last : null;
    if (state.repeatAyahEnabled &&
        lastRow != null &&
        state.repeatAyahDone < state.repeatAyahCount) {
      _lastLoopSeekAt = DateTime.now();
      final target =
          Duration(milliseconds: (lastRow.startSeconds * 1000).round());
      emit(
        state.copyWith(
          repeatAyahDone: state.repeatAyahDone + 1,
          currentAyah: lastRow.ayah,
          position: target,
        ),
      );
      await engine.seek(target);
      await engine.play();
      return;
    }

    if (state.repeatSurah) {
      _pendingInitialPosition = Duration.zero;
      emit(state.copyWith(position: Duration.zero, repeatAyahDone: 0));
      await engine.seek(Duration.zero);
      await engine.play();
      return;
    }

    await moveSurah(1, autoplay: true);
  }

  AyahTiming? _findRowByAyah(List<AyahTiming> rows, int ayahNumber) {
    for (final row in rows) {
      if (row.ayah == ayahNumber) return row;
    }
    return null;
  }

  void _emitNotice(String message) {
    emit(state.copyWith(notice: AudioNotice(id: ++_noticeSeq, message: message)));
  }

  @override
  Future<void> close() async {
    focusCoordinator?.unregisterChannel('quran');
    await _engineSub?.cancel();
    await _downloadsSub?.cancel();
    return super.close();
  }
}
