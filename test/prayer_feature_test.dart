import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/constants/app_strings.dart';
import 'package:quran/core/di/service_locator.dart';
import 'package:quran/core/network/dio_client.dart';
import 'package:quran/core/router/app_routes.dart';
import 'package:quran/core/storage/cache_store.dart';
import 'package:quran/core/storage/prefs_service.dart';
import 'package:quran/core/utils/arabic_text_utils.dart';
import 'package:quran/core/utils/result.dart';
import 'package:quran/features/prayer/data/local/adhan_local_calculator.dart';
import 'package:quran/features/prayer/data/repositories/prayer_repository_impl.dart';
import 'package:quran/features/prayer/domain/models/prayer_day.dart';
import 'package:quran/features/prayer/domain/services/prayer_notification_service.dart';
import 'package:quran/features/prayer/presentation/cubit/prayer_cubit.dart';
import 'package:quran/features/prayer/presentation/widgets/qibla_compass_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/responsive_test_matrix.dart';

class _RecordingNotificationService implements PrayerNotificationService {
  int scheduleCalls = 0;
  int cancelCalls = 0;
  int scheduledNotifications = 0;
  String lastVoice = 'a1';
  bool lastNotifyEnabled = false;
  bool lastAdhanEnabled = false;
  List<PrayerScheduleDayInput> lastDays = const [];
  Map<String, bool> lastPerPrayer = const {};
  String currentTimezone = 'Africa/Cairo';
  bool notifGranted = true;
  bool exactGranted = true;

  @override
  Future<void> cancelAllPrayerNotifications() async {
    cancelCalls++;
    scheduledNotifications = 0;
  }

  @override
  Future<PrayerNotificationPermissions> checkPermissions() async =>
      PrayerNotificationPermissions(
        notificationsGranted: notifGranted,
        exactAlarmsGranted: exactGranted,
      );

  @override
  Future<void> ensureInitialized() async {}

  @override
  Future<String> getLocalTimezoneName() async => currentTimezone;

  @override
  Future<bool> requestExactAlarmPermission() async => exactGranted;

  @override
  Future<PrayerNotificationPermissions> requestNotificationPermission() async =>
      PrayerNotificationPermissions(
        notificationsGranted: notifGranted,
        exactAlarmsGranted: exactGranted,
      );

  @override
  Future<int> scheduleNext7Days({
    required List<PrayerScheduleDayInput> days,
    required Map<String, bool> perPrayerEnabled,
    required int leadMinutes,
    required bool notifyEnabled,
    required bool adhanSoundEnabled,
    required String adhanVoiceId,
    required String locationLabel,
  }) async {
    scheduleCalls++;
    lastDays = days;
    lastPerPrayer = perPrayerEnabled;
    lastVoice = adhanVoiceId;
    lastNotifyEnabled = notifyEnabled;
    lastAdhanEnabled = adhanSoundEnabled;
    if (!notifyEnabled && !adhanSoundEnabled) {
      scheduledNotifications = 0;
      return 0;
    }
    var count = 0;
    for (final _ in days.take(7)) {
      for (final p in prayerAlertOrder) {
        if (perPrayerEnabled[p] == false) continue;
        if (notifyEnabled && leadMinutes > 0) count++;
        count++;
      }
    }
    scheduledNotifications = count;
    return count;
  }

  @override
  Future<void> showTestNotification({
    required String voiceId,
    required bool adhanSoundEnabled,
  }) async {}
}

class _FakeMonthCalendarHttpAdapter implements HttpClientAdapter {
  bool offline = false;
  int calendarHits = 0;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (offline) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: 'Offline',
      );
    }
    if (options.uri.path.contains('calendarByCity') ||
        options.uri.path.contains('calendar/')) {
      calendarHits++;
      final days = List.generate(30, (i) {
        final dd = (i + 1).toString().padLeft(2, '0');
        return {
          'timings': {
            'Fajr': '04:${(10 + (i % 10)).toString().padLeft(2, '0')} (EET)',
            'Sunrise': '05:45 (EET)',
            'Dhuhr': '12:02 (EET)',
            'Asr': '15:32 (EET)',
            'Maghrib': '18:19 (EET)',
            'Isha': '19:40 (EET)',
          },
          'date': {
            'readable': '$dd Apr 2026',
            'gregorian': {'date': '$dd-04-2026'},
            'hijri': {'date': '27-10-1447'},
          },
          'meta': {
            'latitude': 31.0409,
            'longitude': 31.3785,
            'method': {'name': 'Egyptian General Authority of Survey'},
          },
        };
      });
      return ResponseBody.fromString(
        '{"code":200,"status":"OK","data":${_jsonEncodeList(days)}}',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (options.uri.path.contains('/qibla/')) {
      return ResponseBody.fromString(
        '{"code":200,"status":"OK","data":{"latitude":31.0409,"longitude":31.3785,"direction":136.4}}',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    throw DioException(
      requestOptions: options,
      type: DioExceptionType.connectionError,
      error: 'Unexpected path ${options.uri}',
    );
  }

  static String _jsonEncodeList(List<Map<String, dynamic>> list) {
    final buf = StringBuffer('[');
    for (var i = 0; i < list.length; i++) {
      if (i > 0) buf.write(',');
      buf.write(_encodeMap(list[i]));
    }
    buf.write(']');
    return buf.toString();
  }

  static String _encodeMap(Map<String, dynamic> map) {
    final entries = map.entries.map((e) => '"${e.key}":${_encodeVal(e.value)}');
    return '{${entries.join(',')}}';
  }

  static String _encodeVal(dynamic v) {
    if (v is Map<String, dynamic>) return _encodeMap(v);
    if (v is num || v is bool) return v.toString();
    return '"$v"';
  }
}

void main() {
  group('Prayer repository monthly offline cache & adhan_dart fallback', () {
    late Directory tempDir;
    late HiveCacheStore cacheStore;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('ward_prayer_test_');
      cacheStore = await HiveCacheStore.init(directoryPath: tempDir.path);
    });

    tearDown(() async {
      try {
        await cacheStore.clearAll();
      } catch (_) {}
      try {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      } catch (_) {}
    });

    test('caches full month from calendar API and serves remaining days offline',
        () async {
      final adapter = _FakeMonthCalendarHttpAdapter();
      final dioClient = DioClient()..raw.httpClientAdapter = adapter;
      final repo = PrayerRepositoryImpl(
        dioClient: dioClient,
        cacheStore: cacheStore,
      );

      final day1 = await repo.getTimingsByCity(
        city: 'المنصورة',
        country: 'مصر',
        method: 5,
        date: DateTime(2026, 4, 1),
      );
      expect(day1, isA<Success<PrayerDay>>());
      expect(adapter.calendarHits, 1);

      adapter.offline = true;
      final day15 = await repo.getTimingsByCity(
        city: 'المنصورة',
        country: 'مصر',
        method: 5,
        date: DateTime(2026, 4, 15),
      );
      expect(day15, isA<Success<PrayerDay>>());
      expect((day15 as Success<PrayerDay>).fromCache, isTrue);
      expect(day15.data.timeFor('Maghrib'), '18:19 (EET)');
    });

    test('falls back to adhan_dart when completely offline and uncached, respecting Asr madhab',
        () async {
      final adapter = _FakeMonthCalendarHttpAdapter()..offline = true;
      final dioClient = DioClient()..raw.httpClientAdapter = adapter;
      final repo = PrayerRepositoryImpl(
        dioClient: dioClient,
        cacheStore: cacheStore,
      );

      final shafi = await repo.getTimingsByCity(
        city: 'المنصورة',
        country: 'مصر',
        method: 5,
        school: 0,
        date: DateTime(2026, 5, 10),
      );
      final hanafi = await repo.getTimingsByCity(
        city: 'المنصورة',
        country: 'مصر',
        method: 5,
        school: 1,
        date: DateTime(2026, 5, 10),
      );

      expect(shafi, isA<Success<PrayerDay>>());
      expect(hanafi, isA<Success<PrayerDay>>());
      final sDay = (shafi as Success<PrayerDay>).data;
      final hDay = (hanafi as Success<PrayerDay>).data;
      expect(sDay.isLocalFallback, isTrue);
      expect(sDay.timeFor('Asr'), isNot(hDay.timeFor('Asr')));

      final qibla = AdhanLocalCalculator.computeQibla(
        latitude: 30.0444,
        longitude: 31.2357,
      );
      expect(qibla.direction, inInclusiveRange(130.0, 145.0));
    });
  });

  group('PrayerCubit scheduling, permissions, GPS-on-demand & timezone resync',
      () {
    late SharedPreferences prefs;
    late PrefsService prefsService;
    late _RecordingNotificationService notifService;
    late TestFakePrayerLocationService locationService;
    late PrayerCubit cubit;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      prefsService = PrefsService(prefs);
      notifService = _RecordingNotificationService();
      locationService = TestFakePrayerLocationService();
      cubit = PrayerCubit(
        repository: TestFakePrayerRepository(),
        prefsService: prefsService,
        notificationService: notifService,
        locationService: locationService,
        deviceService: TestFakePrayerDeviceService(),
        adhanPlayer: TestFakeAdhanPreviewPlayer(),
        clock: () => DateTime(2026, 4, 15, 11, 30),
        startCountdownTimer: false,
      );
      await cubit.init();
    });

    tearDown(() async {
      await cubit.close();
    });

    test('never calls GPS at init; formats 12-hour times & identifies next prayer',
        () {
      expect(locationService.requestCount, 0);
      expect(cubit.state.today, isNotNull);
      expect(cubit.state.city, 'المنصورة');
      expect(cubit.state.methodId, 5);
      expect(
        ArabicTextUtils.formatTime12Ar(cubit.state.today!.timeFor('Fajr')),
        contains('ص'),
      );
      expect(
        ArabicTextUtils.formatTime12Ar(cubit.state.today!.timeFor('Maghrib')),
        contains('م'),
      );
      expect(cubit.state.nextPrayerKey, isNotNull);
    });

    test('GPS button triggers location request and computes Cairo Qibla',
        () async {
      await cubit.useCurrentLocation();
      expect(locationService.requestCount, 1);
      expect(cubit.state.isUsingGps, isTrue);
      expect(cubit.state.qiblaDegrees, inInclusiveRange(130.0, 145.0));
    });

    test('7-day notification scheduling, per-prayer toggle, voice selection & timezone resync',
        () async {
      expect(cubit.state.notifyEnabled, isFalse);
      await cubit.setNotifyEnabled(true);
      // 7 days * 5 prayers * 2 (lead + exact) = 70 scheduled items
      expect(notifService.lastDays.length, 7);
      expect(cubit.state.scheduledNotificationCount, 70);

      // Disabling Fajr drops 7 * 2 = 14 items -> 56
      await cubit.togglePrayerAlert('Fajr', false);
      expect(cubit.state.scheduledNotificationCount, 56);

      // Selecting another voice reschedules cleanly
      await cubit.setAdhanVoice('a4');
      expect(notifService.lastVoice, 'a4');
      expect(AdhanVoice.all.length, 4);
      expect(AdhanVoice.allAlertVoices.length, 5);

      // Simulating timezone shift on resume triggers resync
      final prevCalls = notifService.scheduleCalls;
      notifService.currentTimezone = 'Asia/Riyadh';
      await cubit.checkSystemChangesAndResync();
      expect(notifService.scheduleCalls, greaterThan(prevCalls));
    });
  });

  group('QiblaCompassCard & PrayerScreen responsive matrix', () {
    testWidgets('QiblaCompassCard shows aligned badge on +-5 deg & fallback without sensor',
        (tester) async {
      final controller = StreamController<CompassEvent>.broadcast();
      await tester.pumpWidget(
        wrapWithWardTheme(
          themeMode: ThemeMode.light,
          child: Scaffold(
            body: SingleChildScrollView(
              child: QiblaCompassCard(
                qiblaDegrees: 136.0,
                isLocating: false,
                onRequestLocation: () {},
                compassStream: controller.stream,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text(AppStrings.qiblaSensorUnavailable), findsOneWidget);

      controller.add(CompassEvent.fromList([138.0, 0.0, 10.0]));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text(AppStrings.qiblaAlignedBadge), findsOneWidget);

      await controller.close();
    });

    testWidgets('PrayerScreen passes full 42-case responsive matrix',
        (tester) async {
      await expectRouteCleanAcrossMatrix(
        tester,
        initialRoute: AppRoutes.prayer,
      );
      getIt.reset();
    });
  });
}
