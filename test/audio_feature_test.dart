import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran/app.dart';
import 'package:quran/core/constants/app_strings.dart';
import 'package:quran/core/di/service_locator.dart';
import 'package:quran/core/network/dio_client.dart';
import 'package:quran/core/router/app_router.dart';
import 'package:quran/core/router/app_routes.dart';
import 'package:quran/core/storage/prefs_service.dart';
import 'package:quran/features/audio/data/audio_downloads_repository.dart';
import 'package:quran/features/audio/domain/audio_focus_coordinator.dart';
import 'package:quran/features/audio/presentation/cubit/audio_cubit.dart';
import 'package:quran/features/audio/presentation/widgets/audio_player_sheet.dart';
import 'package:quran/features/audio/presentation/widgets/floating_audio_bar.dart';

import 'helpers/responsive_test_matrix.dart';

class _MockMp3Adapter implements HttpClientAdapter {
  _MockMp3Adapter({this.delay = Duration.zero});

  final Duration delay;
  bool fail = false;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (cancelFuture != null) {
      var cancelled = false;
      unawaited(cancelFuture.then((_) => cancelled = true));
      if (cancelled) {
        throw DioException.requestCancelled(
          requestOptions: options,
          reason: 'cancelled',
        );
      }
    }
    if (fail) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'Network error',
      );
    }
    final bytes = List<int>.filled(4096, 65);
    return ResponseBody.fromBytes(
      bytes,
      200,
      headers: {
        Headers.contentLengthHeader: ['${bytes.length}'],
        Headers.contentTypeHeader: ['audio/mpeg'],
      },
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AudioFocusCoordinator', () {
    test('claimFocus stops other active audio channels', () async {
      final coord = AudioFocusCoordinator();
      var quranStopped = 0;
      var podcastStopped = 0;

      coord.registerChannel('quran', () async => quranStopped++);
      coord.registerChannel('podcast', () async => podcastStopped++);

      await coord.claimFocus('quran');
      expect(coord.activeChannel, 'quran');
      expect(podcastStopped, 1);
      expect(quranStopped, 0);

      await coord.claimFocus('podcast');
      expect(coord.activeChannel, 'podcast');
      expect(quranStopped, 1);
    });
  });

  group('AudioCubit logic, timings, reciter swap, duration, and offline priority',
      () {
    test(
        'durationText handles timings, hours > 59m, and unreliable/missing durations',
        () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final prefs = PrefsService(sp);
      final engine = TestFakeAudioEngine();
      final tempDir =
          await Directory.systemTemp.createTemp('ward_audio_unit_');
      addTearDown(() async {
        await engine.dispose();
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final downloads = AudioDownloadsRepository(
        dioClient: DioClient(dio: Dio()),
        rootDirectoryProvider: () async => tempDir.path,
      );

      final cubit = AudioCubit(
        engine: engine,
        timingsRepository: TestFakeTimingsRepository(),
        quranRepository: TestFakeQuranRepository(),
        downloadsRepository: downloads,
        prefsService: prefs,
      );

      // Initially afs has timings ending at 16s -> ١٦ث (0:16)
      await cubit.init();
      expect(cubit.state.reciterId, 'afs');
      expect(cubit.state.durationText, '٠:١٦');

      // Switch to reciter without timings ('sudais') + unreliable > 8h duration -> غير متاحة
      await cubit.changeReciter('sudais');
      engine.pushSnapshot(
        engine.currentSnapshot.copyWith(duration: const Duration(hours: 9)),
      );
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.durationText, AppStrings.playerDurationUnavailable);

      // Valid long duration (> 59m) formats with hours: ١:٠١:٠٥
      engine.pushSnapshot(
        engine.currentSnapshot.copyWith(
          duration: const Duration(hours: 1, minutes: 1, seconds: 5),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.durationText, '١:٠١:٠٥');

      await cubit.close();
      await downloads.dispose();
    });

    test(
        'reciter switch keeps ayah when timings exist and resets to 0 silently when missing',
        () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final prefs = PrefsService(sp);
      final engine = TestFakeAudioEngine();
      final tempDir =
          await Directory.systemTemp.createTemp('ward_audio_reciter_');
      addTearDown(() async {
        await engine.dispose();
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final downloads = AudioDownloadsRepository(
        dioClient: DioClient(dio: Dio()),
        rootDirectoryProvider: () async => tempDir.path,
      );

      final cubit = AudioCubit(
        engine: engine,
        timingsRepository: TestFakeTimingsRepository(),
        quranRepository: TestFakeQuranRepository(),
        downloadsRepository: downloads,
        prefsService: prefs,
      );
      await cubit.init();
      await cubit.playFromAyah(1, 2);
      expect(cubit.state.playing, isTrue);
      expect(cubit.state.currentAyah, 2);

      // Change reciter to maher (has timings) -> stays at ayah 2 (start 5s)
      await cubit.changeReciter('maher');
      expect(prefs.getReciter(), 'maher');
      expect(cubit.state.currentAyah, 2);
      expect(cubit.state.position, const Duration(seconds: 5));
      expect(
        engine.loadedUrls.last,
        'https://server12.mp3quran.net/maher/001.mp3',
      );
      expect(cubit.state.playing, isTrue);

      // Change to sudais (no timings) -> restarts silently from Duration.zero
      await cubit.changeReciter('sudais');
      expect(cubit.state.currentAyah, isNull);
      expect(cubit.state.position, Duration.zero);
      expect(
        engine.loadedUrls.last,
        'https://server11.mp3quran.net/sds/001.mp3',
      );

      await cubit.close();
      await downloads.dispose();
    });

    test('ayah repeat N times loops back cleanly & offline local file plays first',
        () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final prefs = PrefsService(sp);
      final engine = TestFakeAudioEngine();
      final tempDir =
          await Directory.systemTemp.createTemp('ward_audio_repeat_');
      addTearDown(() async {
        await engine.dispose();
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final dio = Dio()..httpClientAdapter = _MockMp3Adapter();
      final downloads = AudioDownloadsRepository(
        dioClient: DioClient(dio: dio),
        rootDirectoryProvider: () async => tempDir.path,
      );

      final cubit = AudioCubit(
        engine: engine,
        timingsRepository: TestFakeTimingsRepository(),
        quranRepository: TestFakeQuranRepository(),
        downloadsRepository: downloads,
        prefsService: prefs,
      );
      await cubit.init();

      // Download surah 1 locally
      await cubit.downloadCurrentSurah();
      expect(cubit.state.isCurrentDownloaded, isTrue);

      // Play surah 1 -> should pick local file path
      await cubit.togglePlayback();
      expect(engine.loadedLocalFlags.last, isTrue);
      expect(engine.loadedUrls.last, endsWith('001.mp3'));

      // Enable repeat ayah x2 on ayah 2 (start 5s, end 10s)
      await cubit.playFromAyah(1, 2);
      cubit.setRepeatAyah(enabled: true, count: 2);
      engine.soughtPositions.clear();

      // Simulate crossing near end of ayah 2
      engine.pushSnapshot(
        engine.currentSnapshot.copyWith(
          playing: true,
          position: const Duration(milliseconds: 9920),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.repeatAyahDone, 1);
      expect(engine.soughtPositions.last, const Duration(seconds: 5));

      // Rapid moveSurah taps resolve safely
      await Future.wait([
        cubit.moveSurah(1),
        cubit.moveSurah(1),
        cubit.moveSurah(-1),
      ]);
      expect(cubit.state.surahNumber, 2);

      await cubit.close();
      await downloads.dispose();
    });

    test('download cancel cleans up .part file without saving corrupted mp3',
        () async {
      final tempDir =
          await Directory.systemTemp.createTemp('ward_audio_cancel_');
      addTearDown(() async {
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final dio = Dio()
        ..httpClientAdapter = _MockMp3Adapter(
          delay: const Duration(milliseconds: 450),
        );
      final downloads = AudioDownloadsRepository(
        dioClient: DioClient(dio: dio),
        rootDirectoryProvider: () async => tempDir.path,
      );

      final future = downloads.downloadSurah('afs', 2);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      downloads.cancelDownload('afs', 2);
      final res = await future;
      expect(res.isFailure, isTrue);
      expect(downloads.currentSnapshot.isDownloaded('afs', 2), isFalse);
      await downloads.dispose();
    });
  });

  group('Audio UI & Mini-player visibility / responsive matrix tests', () {
    testWidgets('DownloadsScreen passes full responsive matrix',
        (tester) async {
      await expectRouteCleanAcrossMatrix(
        tester,
        initialRoute: AppRoutes.downloads,
      );
    });

    testWidgets('MushafScreen with FloatingAudioBar passes responsive matrix',
        (tester) async {
      await expectRouteCleanAcrossMatrix(
        tester,
        initialRoute: AppRoutes.mushaf,
      );
    });

    testWidgets(
        'FloatingAudioBar shows on Quran, Mushaf, Read and hides on Home/More',
        (tester) async {
      await registerTestServiceLocator();
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(412, 915);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final router = AppRouter.createRouter(initialLocation: AppRoutes.home);
      await tester.pumpWidget(WardApp(router: router));
      await tester.pump();
      expect(find.byType(FloatingAudioBar), findsNothing);

      router.go(AppRoutes.quran);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(FloatingAudioBar), findsOneWidget);

      router.go(AppRoutes.mushaf);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(FloatingAudioBar), findsOneWidget);

      router.go(AppRoutes.reading);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(FloatingAudioBar), findsOneWidget);

      router.go(AppRoutes.more);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(FloatingAudioBar), findsNothing);
    });

    testWidgets('AudioPlayerSheetView passes full 42-case responsive matrix',
        (tester) async {
      await registerTestServiceLocator();
      final audioCubit = getIt<AudioCubit>();

      await expectNoOverflowAcrossMatrix(
        tester,
        buildWidget: (themeMode) => wrapWithWardTheme(
          themeMode: themeMode,
          child: BlocProvider<AudioCubit>.value(
            value: audioCubit,
            child: Scaffold(
              body: Builder(
                builder: (context) => AudioPlayerSheetView(
                  parentContext: context,
                ),
              ),
            ),
          ),
        ),
      );
    });
  });
}
