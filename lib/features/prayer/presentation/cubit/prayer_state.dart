import 'package:equatable/equatable.dart';

import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../data/services/prayer_device_service.dart';
import '../../domain/models/prayer_day.dart';
import '../../domain/services/prayer_notification_service.dart';

class PrayerState extends Equatable {
  const PrayerState({
    this.isLoading = true,
    this.isLocating = false,
    this.city = 'المنصورة',
    this.country = 'مصر',
    this.locationLabel = 'المنصورة، مصر',
    this.isUsingGps = false,
    this.latitude,
    this.longitude,
    this.methodId = 5,
    this.asrMadhab = 0,
    this.today,
    this.nextPrayerKey,
    this.nextPrayerCountdownSeconds = 0,
    this.qiblaDegrees,
    this.notifyEnabled = false,
    this.leadMinutes = 5,
    this.adhanSoundEnabled = true,
    this.adhanVoiceId = 'a1',
    this.perPrayerEnabled = const {
      'Fajr': true,
      'Dhuhr': true,
      'Asr': true,
      'Maghrib': true,
      'Isha': true,
    },
    this.permissions = const PrayerNotificationPermissions(
      notificationsGranted: true,
      exactAlarmsGranted: true,
    ),
    this.batteryStatus = const DeviceBatteryStatus(
      sdkInt: 0,
      manufacturer: '',
      brand: '',
      isIgnoringBatteryOptimizations: true,
    ),
    this.scheduledNotificationCount = 0,
    this.isPlayingAdhanTest = false,
    this.statusMessage,
    this.errorMessage,
    this.canOpenAppSettingsForLocation = false,
    this.toastMessage,
    this.toastSeq = 0,
  });

  final bool isLoading;
  final bool isLocating;
  final String city;
  final String country;
  final String locationLabel;
  final bool isUsingGps;
  final double? latitude;
  final double? longitude;
  final int methodId;
  final int asrMadhab;
  final PrayerDay? today;
  final String? nextPrayerKey;
  final int nextPrayerCountdownSeconds;
  final double? qiblaDegrees;
  final bool notifyEnabled;
  final int leadMinutes;
  final bool adhanSoundEnabled;
  final String adhanVoiceId;
  final Map<String, bool> perPrayerEnabled;
  final PrayerNotificationPermissions permissions;
  final DeviceBatteryStatus batteryStatus;
  final int scheduledNotificationCount;
  final bool isPlayingAdhanTest;
  final String? statusMessage;
  final String? errorMessage;
  final bool canOpenAppSettingsForLocation;
  final String? toastMessage;
  final int toastSeq;

  String get countdownText {
    final total = nextPrayerCountdownSeconds < 0 ? 0 : nextPrayerCountdownSeconds;
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    return '${arNum(h.toString().padLeft(2, '0'))}:'
        '${arNum(m.toString().padLeft(2, '0'))}:'
        '${arNum(s.toString().padLeft(2, '0'))}';
  }

  String get dateHeaderText {
    final day = today;
    if (day == null) return '—';
    if (day.hijriDate.isNotEmpty) {
      return '${ArabicTextUtils.normalize(day.hijriDate).isEmpty ? '' : arNum(day.hijriDate)} هـ · ${day.readableDate}';
    }
    return day.readableDate.isNotEmpty ? day.readableDate : 'مواقيت اليوم';
  }

  PrayerState copyWith({
    bool? isLoading,
    bool? isLocating,
    String? city,
    String? country,
    String? locationLabel,
    bool? isUsingGps,
    double? latitude,
    double? longitude,
    bool clearCoords = false,
    int? methodId,
    int? asrMadhab,
    PrayerDay? today,
    String? nextPrayerKey,
    bool clearNextPrayer = false,
    int? nextPrayerCountdownSeconds,
    double? qiblaDegrees,
    bool clearQibla = false,
    bool? notifyEnabled,
    int? leadMinutes,
    bool? adhanSoundEnabled,
    String? adhanVoiceId,
    Map<String, bool>? perPrayerEnabled,
    PrayerNotificationPermissions? permissions,
    DeviceBatteryStatus? batteryStatus,
    int? scheduledNotificationCount,
    bool? isPlayingAdhanTest,
    String? statusMessage,
    bool clearStatusMessage = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? canOpenAppSettingsForLocation,
    String? toastMessage,
    bool clearToast = false,
    int? toastSeq,
  }) {
    return PrayerState(
      isLoading: isLoading ?? this.isLoading,
      isLocating: isLocating ?? this.isLocating,
      city: city ?? this.city,
      country: country ?? this.country,
      locationLabel: locationLabel ?? this.locationLabel,
      isUsingGps: isUsingGps ?? this.isUsingGps,
      latitude: clearCoords ? null : (latitude ?? this.latitude),
      longitude: clearCoords ? null : (longitude ?? this.longitude),
      methodId: methodId ?? this.methodId,
      asrMadhab: asrMadhab ?? this.asrMadhab,
      today: today ?? this.today,
      nextPrayerKey:
          clearNextPrayer ? null : (nextPrayerKey ?? this.nextPrayerKey),
      nextPrayerCountdownSeconds:
          nextPrayerCountdownSeconds ?? this.nextPrayerCountdownSeconds,
      qiblaDegrees: clearQibla ? null : (qiblaDegrees ?? this.qiblaDegrees),
      notifyEnabled: notifyEnabled ?? this.notifyEnabled,
      leadMinutes: leadMinutes ?? this.leadMinutes,
      adhanSoundEnabled: adhanSoundEnabled ?? this.adhanSoundEnabled,
      adhanVoiceId: adhanVoiceId ?? this.adhanVoiceId,
      perPrayerEnabled: perPrayerEnabled ?? this.perPrayerEnabled,
      permissions: permissions ?? this.permissions,
      batteryStatus: batteryStatus ?? this.batteryStatus,
      scheduledNotificationCount:
          scheduledNotificationCount ?? this.scheduledNotificationCount,
      isPlayingAdhanTest: isPlayingAdhanTest ?? this.isPlayingAdhanTest,
      statusMessage:
          clearStatusMessage ? null : (statusMessage ?? this.statusMessage),
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      canOpenAppSettingsForLocation:
          canOpenAppSettingsForLocation ?? this.canOpenAppSettingsForLocation,
      toastMessage: clearToast ? null : (toastMessage ?? this.toastMessage),
      toastSeq: toastSeq ?? this.toastSeq,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isLocating,
        city,
        country,
        locationLabel,
        isUsingGps,
        latitude,
        longitude,
        methodId,
        asrMadhab,
        today,
        nextPrayerKey,
        nextPrayerCountdownSeconds,
        qiblaDegrees,
        notifyEnabled,
        leadMinutes,
        adhanSoundEnabled,
        adhanVoiceId,
        perPrayerEnabled,
        permissions.notificationsGranted,
        permissions.exactAlarmsGranted,
        batteryStatus.sdkInt,
        batteryStatus.manufacturer,
        batteryStatus.isIgnoringBatteryOptimizations,
        scheduledNotificationCount,
        isPlayingAdhanTest,
        statusMessage,
        errorMessage,
        canOpenAppSettingsForLocation,
        toastMessage,
        toastSeq,
      ];
}
