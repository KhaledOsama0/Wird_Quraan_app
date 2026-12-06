import '../../domain/models/prayer_day.dart';

class PrayerNotificationPermissions {
  const PrayerNotificationPermissions({
    required this.notificationsGranted,
    required this.exactAlarmsGranted,
  });

  final bool notificationsGranted;
  final bool exactAlarmsGranted;
}

class PrayerScheduleDayInput {
  const PrayerScheduleDayInput({
    required this.date,
    required this.day,
  });

  final DateTime date;
  final PrayerDay day;
}

abstract interface class PrayerNotificationService {
  Future<void> ensureInitialized();

  Future<String> getLocalTimezoneName();

  Future<PrayerNotificationPermissions> checkPermissions();

  Future<PrayerNotificationPermissions> requestNotificationPermission();

  Future<bool> requestExactAlarmPermission();

  Future<int> scheduleNext7Days({
    required List<PrayerScheduleDayInput> days,
    required Map<String, bool> perPrayerEnabled,
    required int leadMinutes,
    required bool notifyEnabled,
    required bool adhanSoundEnabled,
    required String adhanVoiceId,
    required String locationLabel,
  });

  Future<void> cancelAllPrayerNotifications();

  Future<void> showTestNotification({
    required String voiceId,
    required bool adhanSoundEnabled,
  });
}

/// No-op implementation for headless tests or unsupported desktop hosts.
class NoopPrayerNotificationService implements PrayerNotificationService {
  int scheduledCount = 0;

  @override
  Future<void> cancelAllPrayerNotifications() async {
    scheduledCount = 0;
  }

  @override
  Future<PrayerNotificationPermissions> checkPermissions() async =>
      const PrayerNotificationPermissions(
        notificationsGranted: true,
        exactAlarmsGranted: true,
      );

  @override
  Future<void> ensureInitialized() async {}

  @override
  Future<String> getLocalTimezoneName() async => 'Africa/Cairo';

  @override
  Future<bool> requestExactAlarmPermission() async => true;

  @override
  Future<PrayerNotificationPermissions> requestNotificationPermission() async =>
      const PrayerNotificationPermissions(
        notificationsGranted: true,
        exactAlarmsGranted: true,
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
    scheduledCount = notifyEnabled || adhanSoundEnabled ? days.length : 0;
    return scheduledCount;
  }

  @override
  Future<void> showTestNotification({
    required String voiceId,
    required bool adhanSoundEnabled,
  }) async {}
}
