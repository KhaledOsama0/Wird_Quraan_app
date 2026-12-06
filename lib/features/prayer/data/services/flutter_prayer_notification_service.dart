import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../domain/models/prayer_day.dart';
import '../../domain/services/prayer_notification_service.dart';

class FlutterPrayerNotificationService implements PrayerNotificationService {
  FlutterPrayerNotificationService([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  static const int _baseId = 7000;
  static const int _maxManagedSlots = 120;
  static const String _leadChannelId = 'ward_prayer_lead_v1';
  static const String _silentChannelId = 'ward_prayer_silent_v1';

  @override
  Future<void> ensureInitialized() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    await _syncTimezone();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/launcher_icon',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  Future<String> _syncTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      final loc = tz.getLocation(info.identifier);
      tz.setLocalLocation(loc);
      return info.identifier;
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
      return 'UTC';
    }
  }

  @override
  Future<String> getLocalTimezoneName() async {
    tz_data.initializeTimeZones();
    return _syncTimezone();
  }

  @override
  Future<PrayerNotificationPermissions> checkPermissions() async {
    await ensureInitialized();
    if (kIsWeb) {
      return const PrayerNotificationPermissions(
        notificationsGranted: true,
        exactAlarmsGranted: true,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      bool notifGranted = true;
      bool exactGranted = true;
      try {
        notifGranted = (await android?.areNotificationsEnabled()) ?? true;
      } catch (_) {}
      try {
        exactGranted = (await android?.canScheduleExactNotifications()) ?? true;
      } catch (_) {}
      return PrayerNotificationPermissions(
        notificationsGranted: notifGranted,
        exactAlarmsGranted: exactGranted,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final opts = await ios?.checkPermissions();
      return PrayerNotificationPermissions(
        notificationsGranted: opts?.isEnabled ?? true,
        exactAlarmsGranted: true,
      );
    }
    return const PrayerNotificationPermissions(
      notificationsGranted: true,
      exactAlarmsGranted: true,
    );
  }

  @override
  Future<PrayerNotificationPermissions> requestNotificationPermission() async {
    await ensureInitialized();
    if (kIsWeb) {
      return const PrayerNotificationPermissions(
        notificationsGranted: true,
        exactAlarmsGranted: true,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      try {
        await android?.requestNotificationsPermission();
      } catch (_) {}
      return checkPermissions();
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final granted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return PrayerNotificationPermissions(
        notificationsGranted: granted ?? false,
        exactAlarmsGranted: true,
      );
    }
    return checkPermissions();
  }

  @override
  Future<bool> requestExactAlarmPermission() async {
    await ensureInitialized();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    try {
      final granted = await android?.requestExactAlarmsPermission();
      return granted ?? (await checkPermissions()).exactAlarmsGranted;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> cancelAllPrayerNotifications() async {
    await ensureInitialized();
    for (var i = 0; i < _maxManagedSlots; i++) {
      await _plugin.cancel(id: _baseId + i);
    }
  }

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
    await ensureInitialized();
    await _syncTimezone();
    await cancelAllPrayerNotifications();

    if (!notifyEnabled && !adhanSoundEnabled) {
      return 0;
    }

    final perms = await checkPermissions();
    final scheduleMode = perms.exactAlarmsGranted
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final voice = AdhanVoice.byId(adhanVoiceId);
    final now = tz.TZDateTime.now(tz.local);
    var scheduledCount = 0;

    final boundedDays = days.take(7).toList(growable: false);
    for (var dayIdx = 0; dayIdx < boundedDays.length; dayIdx++) {
      final entry = boundedDays[dayIdx];
      for (var pIdx = 0; pIdx < prayerAlertOrder.length; pIdx++) {
        final prayerKey = prayerAlertOrder[pIdx];
        if (perPrayerEnabled[prayerKey] == false) continue;

        final parsed = _parseLocalPrayerDateTime(
          entry.date,
          entry.day.timeFor(prayerKey),
        );
        if (parsed == null) continue;

        final prayerName = arabicPrayerName(prayerKey);
        final timeLabel =
            ArabicTextUtils.formatTime12Ar(entry.day.timeFor(prayerKey));

        // 1. Pre-prayer reminder (only when notifyEnabled && leadMinutes > 0).
        if (notifyEnabled && leadMinutes > 0) {
          final leadDate = parsed.subtract(Duration(minutes: leadMinutes));
          if (leadDate.isAfter(now)) {
            final slotId = _baseId + (dayIdx * 10) + (pIdx * 2);
            await _plugin.zonedSchedule(
              id: slotId,
              title: 'اقتربت صلاة $prayerName · وِرد',
              body:
                  'متبقٍ ${arNum(leadMinutes)} دقائق على أذان $prayerName ($timeLabel)${locationLabel.isNotEmpty ? ' — $locationLabel' : ''}',
              scheduledDate: leadDate,
              notificationDetails: _leadNotificationDetails(),
              androidScheduleMode: scheduleMode,
              payload: 'prayer:lead:$prayerKey',
            );
            scheduledCount++;
          }
        }

        // 2. Exact prayer time notification (with bundled short clip <=22s if adhanSoundEnabled).
        if (parsed.isAfter(now)) {
          final slotId = _baseId + (dayIdx * 10) + (pIdx * 2) + 1;
          await _plugin.zonedSchedule(
            id: slotId,
            title: 'أذان $prayerName · وِرد',
            body:
                'حان الآن وقت صلاة $prayerName ($timeLabel)${locationLabel.isNotEmpty ? ' — $locationLabel' : ''}',
            scheduledDate: parsed,
            notificationDetails: _adhanNotificationDetails(
              voice: voice,
              withSound: adhanSoundEnabled,
            ),
            androidScheduleMode: scheduleMode,
            payload: 'prayer:exact:$prayerKey',
          );
          scheduledCount++;
        }
      }
    }

    return scheduledCount;
  }

  @override
  Future<void> showTestNotification({
    required String voiceId,
    required bool adhanSoundEnabled,
  }) async {
    await ensureInitialized();
    final voice = AdhanVoice.byId(voiceId);
    await _plugin.show(
      id: _baseId + 199,
      title: AppStrings.adhanTestNotificationTitle,
      body: AppStrings.adhanTestNotificationBody,
      notificationDetails: _adhanNotificationDetails(
        voice: voice,
        withSound: adhanSoundEnabled,
      ),
      payload: 'prayer:test',
    );
  }

  tz.TZDateTime? _parseLocalPrayerDateTime(DateTime day, String? rawTime) {
    final cleaned = ArabicTextUtils.cleanTime(rawTime);
    final parts = cleaned.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return tz.TZDateTime(tz.local, day.year, day.month, day.day, hour, minute);
  }

  NotificationDetails _leadNotificationDetails() {
    const android = AndroidNotificationDetails(
      _leadChannelId,
      'تنبيهات ما قبل الصلاة',
      channelDescription: 'تنبيهات مسبقة قبل دخول وقت الصلاة',
      importance: Importance.high,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound('adhan_chime'),
      playSound: true,
    );
    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    return const NotificationDetails(android: android, iOS: ios);
  }

  NotificationDetails _adhanNotificationDetails({
    required AdhanVoice voice,
    required bool withSound,
  }) {
    final android = withSound
        ? AndroidNotificationDetails(
            voice.channelId,
            'أذان الصلاة (${voice.label})',
            channelDescription: 'تنبيهات دخول وقت الصلاة بصوت الأذان المحدد',
            importance: Importance.max,
            priority: Priority.high,
            sound: RawResourceAndroidNotificationSound(voice.rawResourceName),
            playSound: true,
          )
        : const AndroidNotificationDetails(
            _silentChannelId,
            'تنبيهات الصلاة الصامتة',
            channelDescription: 'إشعارات دخول وقت الصلاة دون صوت أذان',
            importance: Importance.high,
            priority: Priority.high,
            playSound: false,
          );
    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    return NotificationDetails(android: android, iOS: ios);
  }
}
