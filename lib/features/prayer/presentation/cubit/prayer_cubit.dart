import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/storage/prefs_models.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../../../core/utils/result.dart';
import '../../data/local/adhan_local_calculator.dart';
import '../../data/services/adhan_preview_player.dart';
import '../../data/services/geolocator_prayer_location_service.dart';
import '../../data/services/prayer_device_service.dart';
import '../../domain/models/prayer_day.dart';
import '../../domain/repositories/prayer_repository.dart';
import '../../domain/services/prayer_notification_service.dart';
import 'prayer_state.dart';

class PrayerCubit extends Cubit<PrayerState> with WidgetsBindingObserver {
  PrayerCubit({
    required this.repository,
    required PrefsService prefsService,
    required this.notificationService,
    required this.locationService,
    required this.deviceService,
    required this.adhanPlayer,
    DateTime Function()? clock,
    this.startCountdownTimer = true,
  })  : _prefsService = prefsService,
        _clock = clock ?? DateTime.now,
        super(PrayerState(
          city: prefsService.getCity().city,
          country: prefsService.getCity().country,
          locationLabel: prefsService.getPrayerCoords()?.isGps == true
              ? prefsService.getPrayerCoords()!.label
              : '${prefsService.getCity().city}، ${prefsService.getCity().country}',
          isUsingGps: prefsService.getPrayerCoords()?.isGps == true,
          latitude: prefsService.getPrayerCoords()?.latitude,
          longitude: prefsService.getPrayerCoords()?.longitude,
          methodId: prefsService.getPrayerMethod(),
          asrMadhab: prefsService.getPrayerAsrMadhab(),
          notifyEnabled: prefsService.getPrayerNotify(),
          leadMinutes: prefsService.getPrayerLeadMinutes(),
          adhanSoundEnabled: prefsService.getAdhanSoundEnabled(),
          adhanVoiceId: prefsService.getAdhanVoice(),
          perPrayerEnabled: prefsService.getPrayerPerPrayerEnabled(),
        )) {
    _adhanSub = adhanPlayer.playingStream.listen((playing) {
      if (!isClosed && playing != state.isPlayingAdhanTest) {
        emit(state.copyWith(isPlayingAdhanTest: playing));
      }
    });
    if (startCountdownTimer) {
      WidgetsBinding.instance.addObserver(this);
    }
  }

  final PrayerRepository repository;
  final PrefsService _prefsService;
  final PrayerNotificationService notificationService;
  final PrayerLocationService locationService;
  final PrayerDeviceService deviceService;
  final AdhanPreviewPlayer adhanPlayer;
  final DateTime Function() _clock;
  final bool startCountdownTimer;

  PrayerRepository get _repository => repository;
  PrayerNotificationService get _notificationService => notificationService;
  PrayerLocationService get _locationService => locationService;
  PrayerDeviceService get _deviceService => deviceService;
  AdhanPreviewPlayer get _adhanPlayer => adhanPlayer;
  bool get _startCountdownTimer => startCountdownTimer;

  Timer? _countdownTimer;
  StreamSubscription<bool>? _adhanSub;
  String? _lastKnownLocalDay;
  String? _lastKnownTimezone;

  Future<void> init() async {
    _lastKnownLocalDay = ArabicTextUtils.localDate(_clock());
    await _notificationService.ensureInitialized();
    _lastKnownTimezone = await _notificationService.getLocalTimezoneName();
    await _prefsService.setPrayerLastTimezone(_lastKnownTimezone!);
    await refreshDeviceStatus();

    await reloadCurrentLocation();
    _startTickerIfNeeded();
  }

  void _startTickerIfNeeded() {
    if (!_startCountdownTimer) return;
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _onTick();
    });
  }

  void _onTick() {
    if (isClosed) return;
    final now = _clock();
    final currentDay = ArabicTextUtils.localDate(now);
    if (_lastKnownLocalDay != null && _lastKnownLocalDay != currentDay) {
      _lastKnownLocalDay = currentDay;
      unawaited(reloadCurrentLocation());
      return;
    }
    _emitCountdown(now);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(checkSystemChangesAndResync());
    }
  }

  Future<void> checkSystemChangesAndResync() async {
    if (isClosed) return;
    await refreshDeviceStatus();
    final tzName = await _notificationService.getLocalTimezoneName();
    final savedTz = _prefsService.getPrayerLastTimezone();
    final systemFlag = _prefsService.consumePrayerNeedsResync();
    final todayStr = ArabicTextUtils.localDate(_clock());

    if (systemFlag ||
        (savedTz != null && savedTz != tzName) ||
        (_lastKnownTimezone != null && _lastKnownTimezone != tzName) ||
        (_lastKnownLocalDay != null && _lastKnownLocalDay != todayStr)) {
      _lastKnownTimezone = tzName;
      _lastKnownLocalDay = todayStr;
      await _prefsService.setPrayerLastTimezone(tzName);
      await reloadCurrentLocation();
    } else {
      await _reschedule7Days();
    }
  }

  Future<void> refreshDeviceStatus() async {
    final perms = await _notificationService.checkPermissions();
    final battery = await _deviceService.getBatteryStatus();
    if (!isClosed) {
      emit(state.copyWith(permissions: perms, batteryStatus: battery));
    }
  }

  Future<void> reloadCurrentLocation() async {
    if (state.isUsingGps &&
        state.latitude != null &&
        state.longitude != null) {
      await _loadByCoordsInternal(
        latitude: state.latitude!,
        longitude: state.longitude!,
        label: state.locationLabel,
        isGps: true,
      );
    } else {
      await loadByCity(state.city, state.country, saveCity: false);
    }
  }

  Future<void> loadByCity(
    String city,
    String country, {
    bool saveCity = true,
    double? presetLatitude,
    double? presetLongitude,
  }) async {
    final cleanCity = city.trim();
    final cleanCountry = country.trim();
    if (cleanCity.isEmpty || cleanCountry.isEmpty) {
      _showToast(AppStrings.prayerEnterCityCountryToast);
      return;
    }

    final preset = presetLatitude != null && presetLongitude != null
        ? PrayerCityPreset(
            city: cleanCity,
            country: cleanCountry,
            latitude: presetLatitude,
            longitude: presetLongitude,
            defaultMethod: state.methodId,
          )
        : PrayerCityPreset.findMatch(cleanCity, cleanCountry);

    emit(
      state.copyWith(
        isLoading: state.today == null,
        city: cleanCity,
        country: cleanCountry,
        locationLabel: '$cleanCity، $cleanCountry',
        isUsingGps: false,
        latitude: preset?.latitude,
        longitude: preset?.longitude,
        clearCoords: preset == null,
        clearErrorMessage: true,
        canOpenAppSettingsForLocation: false,
      ),
    );

    if (saveCity) {
      await _prefsService.setCity(SavedCity(city: cleanCity, country: cleanCountry));
      if (preset != null) {
        await _prefsService.setPrayerCoords(
          SavedPrayerCoords(
            latitude: preset.latitude,
            longitude: preset.longitude,
            label: '$cleanCity، $cleanCountry',
            isGps: false,
          ),
        );
      } else {
        await _prefsService.setPrayerCoords(null);
      }
    }

    final now = _clock();
    final result = await _repository.getTimingsByCity(
      city: cleanCity,
      country: cleanCountry,
      method: state.methodId,
      school: state.asrMadhab,
      date: now,
    );
    if (isClosed) return;

    switch (result) {
      case Success<PrayerDay>(:final data):
        final resolvedLat = data.latitude ?? preset?.latitude ?? state.latitude;
        final resolvedLon = data.longitude ?? preset?.longitude ?? state.longitude;
        if (resolvedLat != null && resolvedLon != null) {
          await _prefsService.setPrayerCoords(
            SavedPrayerCoords(
              latitude: resolvedLat,
              longitude: resolvedLon,
              label: '$cleanCity، $cleanCountry',
              isGps: false,
            ),
          );
        }
        emit(
          state.copyWith(
            isLoading: false,
            today: data,
            latitude: resolvedLat,
            longitude: resolvedLon,
            statusMessage: data.isLocalFallback
                ? AppStrings.prayerLocalFallbackNote
                : '${AppStrings.prayerMethodNotePrefix}${data.methodName.isNotEmpty ? data.methodName : CalculationMethodOption.byId(state.methodId).nameAr}${AppStrings.prayerMethodNoteSuffix}',
            clearErrorMessage: true,
          ),
        );
        _emitCountdown(_clock());
        if (resolvedLat != null && resolvedLon != null) {
          unawaited(_resolveQibla(resolvedLat, resolvedLon));
        }
        await _reschedule7Days();
      case Failure<PrayerDay>(:final message):
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: message,
          ),
        );
    }
  }

  /// Explicitly triggered ONLY when user taps a location / Qibla-by-GPS button.
  Future<void> useCurrentLocation() async {
    emit(
      state.copyWith(
        isLocating: true,
        canOpenAppSettingsForLocation: false,
        statusMessage: AppStrings.prayerCalculatingLocation,
        clearErrorMessage: true,
      ),
    );

    final lookup = await _locationService.requestCurrentPosition();
    if (isClosed) return;

    if (!lookup.isSuccess) {
      emit(
        state.copyWith(
          isLocating: false,
          errorMessage: lookup.errorMessage,
          canOpenAppSettingsForLocation:
              lookup.status == LocationLookupStatus.deniedForever ||
                  lookup.status == LocationLookupStatus.serviceDisabled,
        ),
      );
      if (lookup.errorMessage != null) {
        _showToast(lookup.errorMessage!);
      }
      return;
    }

    await _prefsService.setPrayerCoords(
      SavedPrayerCoords(
        latitude: lookup.latitude!,
        longitude: lookup.longitude!,
        label: AppStrings.prayerCurrentLocationLabel,
        isGps: true,
      ),
    );

    await _loadByCoordsInternal(
      latitude: lookup.latitude!,
      longitude: lookup.longitude!,
      label: AppStrings.prayerCurrentLocationLabel,
      isGps: true,
    );
  }

  Future<void> _loadByCoordsInternal({
    required double latitude,
    required double longitude,
    required String label,
    required bool isGps,
  }) async {
    emit(
      state.copyWith(
        isLoading: state.today == null,
        isLocating: false,
        isUsingGps: isGps,
        locationLabel: label,
        latitude: latitude,
        longitude: longitude,
        clearErrorMessage: true,
      ),
    );

    final now = _clock();
    final result = await _repository.getTimingsByCoords(
      latitude: latitude,
      longitude: longitude,
      method: state.methodId,
      school: state.asrMadhab,
      date: now,
    );
    if (isClosed) return;

    switch (result) {
      case Success<PrayerDay>(:final data):
        emit(
          state.copyWith(
            isLoading: false,
            today: data,
            statusMessage: data.isLocalFallback
                ? AppStrings.prayerLocalFallbackNote
                : '${AppStrings.prayerMethodNotePrefix}${data.methodName.isNotEmpty ? data.methodName : CalculationMethodOption.byId(state.methodId).nameAr}${AppStrings.prayerMethodNoteSuffix}',
            clearErrorMessage: true,
          ),
        );
        _emitCountdown(_clock());
        unawaited(_resolveQibla(latitude, longitude));
        await _reschedule7Days();
      case Failure<PrayerDay>(:final message):
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: message,
          ),
        );
    }
  }

  Future<void> _resolveQibla(double latitude, double longitude) async {
    // Immediate local angle for snappy UI, then refine with API if available.
    final local = AdhanLocalCalculator.computeQibla(
      latitude: latitude,
      longitude: longitude,
    );
    if (!isClosed) {
      emit(state.copyWith(qiblaDegrees: local.direction));
    }
    final res = await _repository.getQibla(
      latitude: latitude,
      longitude: longitude,
    );
    if (isClosed) return;
    if (res case Success<QiblaDirection>(:final data)) {
      emit(state.copyWith(qiblaDegrees: data.direction));
    }
  }

  Future<void> openLocationSettings() async {
    await _locationService.openAppSettings();
  }

  Future<void> setCalculationMethod(int methodId) async {
    if (methodId == state.methodId) return;
    await _prefsService.setPrayerMethod(methodId);
    emit(state.copyWith(methodId: methodId));
    await reloadCurrentLocation();
  }

  Future<void> setAsrMadhab(int school) async {
    final normalized = school == 1 ? 1 : 0;
    if (normalized == state.asrMadhab) return;
    await _prefsService.setPrayerAsrMadhab(normalized);
    emit(state.copyWith(asrMadhab: normalized));
    await reloadCurrentLocation();
  }

  Future<void> setNotifyEnabled(bool enabled) async {
    if (enabled) {
      final perms = await _notificationService.requestNotificationPermission();
      emit(state.copyWith(permissions: perms));
      if (!perms.notificationsGranted) {
        await _prefsService.setPrayerNotify(false);
        emit(state.copyWith(notifyEnabled: false));
        _showToast(AppStrings.adhanPermissionDeniedToast);
        return;
      }
    }
    await _prefsService.setPrayerNotify(enabled);
    emit(state.copyWith(notifyEnabled: enabled));
    await _reschedule7Days();
    if (enabled) {
      _showToast(AppStrings.adhanScheduledToast);
    }
  }

  Future<void> setLeadMinutes(int minutes) async {
    await _prefsService.setPrayerLeadMinutes(minutes);
    emit(state.copyWith(leadMinutes: minutes));
    await _reschedule7Days();
  }

  Future<void> setAdhanSoundEnabled(bool enabled) async {
    await _prefsService.setAdhanSoundEnabled(enabled);
    emit(state.copyWith(adhanSoundEnabled: enabled));
    await _reschedule7Days();
  }

  Future<void> setAdhanVoice(String voiceId) async {
    await _prefsService.setAdhanVoice(voiceId);
    emit(state.copyWith(adhanVoiceId: voiceId));
    await _reschedule7Days();
  }

  Future<void> togglePrayerAlert(String prayerKey, bool enabled) async {
    if (!prayerAlertOrder.contains(prayerKey)) return;
    final updated = Map<String, bool>.from(state.perPrayerEnabled);
    updated[prayerKey] = enabled;
    await _prefsService.setPrayerPerPrayerEnabled(updated);
    emit(state.copyWith(perPrayerEnabled: updated));
    await _reschedule7Days();
  }

  Future<void> requestExactAlarmPermission() async {
    await _notificationService.requestExactAlarmPermission();
    await refreshDeviceStatus();
    await _reschedule7Days();
  }

  Future<void> requestNotificationPermissionExplicit() async {
    final perms = await _notificationService.requestNotificationPermission();
    emit(state.copyWith(permissions: perms));
    if (perms.notificationsGranted && state.notifyEnabled) {
      await _reschedule7Days();
    }
  }

  Future<void> openBatteryOptimizationSettings() async {
    await _deviceService.openBatteryOptimizationSettings();
    await refreshDeviceStatus();
  }

  Future<void> playTestAdhan() async {
    try {
      await _adhanPlayer.playVoice(state.adhanVoiceId);
      _showToast(AppStrings.adhanTestToast);
    } catch (_) {
      _showToast('تعذّر تشغيل مقطع الأذان التجريبي.');
    }
  }

  Future<void> stopTestAdhan() async {
    await _adhanPlayer.stop();
    _showToast(AppStrings.adhanStoppedToast);
  }

  Future<void> sendTestNotification() async {
    final perms = await _notificationService.requestNotificationPermission();
    emit(state.copyWith(permissions: perms));
    await _notificationService.showTestNotification(
      voiceId: state.adhanVoiceId,
      adhanSoundEnabled: state.adhanSoundEnabled,
    );
  }

  Future<void> _reschedule7Days() async {
    if (!state.notifyEnabled && !state.adhanSoundEnabled) {
      await _notificationService.cancelAllPrayerNotifications();
      if (!isClosed) {
        emit(state.copyWith(scheduledNotificationCount: 0));
      }
      return;
    }

    final baseNow = _clock();
    final days = <PrayerScheduleDayInput>[];
    for (var offset = 0; offset < 7; offset++) {
      final d = DateTime(baseNow.year, baseNow.month, baseNow.day + offset);
      final Result<PrayerDay> res =
          state.isUsingGps && state.latitude != null && state.longitude != null
              ? await _repository.getTimingsByCoords(
                  latitude: state.latitude!,
                  longitude: state.longitude!,
                  method: state.methodId,
                  school: state.asrMadhab,
                  date: d,
                )
              : await _repository.getTimingsByCity(
                  city: state.city,
                  country: state.country,
                  method: state.methodId,
                  school: state.asrMadhab,
                  date: d,
                );
      if (res case Success<PrayerDay>(:final data)) {
        days.add(PrayerScheduleDayInput(date: d, day: data));
      } else if (state.latitude != null && state.longitude != null) {
        days.add(
          PrayerScheduleDayInput(
            date: d,
            day: AdhanLocalCalculator.computeDay(
              latitude: state.latitude!,
              longitude: state.longitude!,
              date: d,
              method: state.methodId,
              school: state.asrMadhab,
            ),
          ),
        );
      }
    }

    final count = await _notificationService.scheduleNext7Days(
      days: days,
      perPrayerEnabled: state.perPrayerEnabled,
      leadMinutes: state.leadMinutes,
      notifyEnabled: state.notifyEnabled,
      adhanSoundEnabled: state.adhanSoundEnabled,
      adhanVoiceId: state.adhanVoiceId,
      locationLabel: state.locationLabel,
    );
    if (!isClosed) {
      emit(state.copyWith(scheduledNotificationCount: count));
    }
  }

  void _emitCountdown(DateTime now) {
    final day = state.today;
    if (day == null) return;

    String? nextKey;
    DateTime? nextDateTime;
    for (final key in prayerDisplayOrder) {
      final candidate = _parseTodayTime(now, day.timeFor(key));
      if (candidate != null && candidate.isAfter(now)) {
        nextKey = key;
        nextDateTime = candidate;
        break;
      }
    }

    if (nextKey == null) {
      final fajr = _parseTodayTime(now, day.timeFor('Fajr'));
      if (fajr != null) {
        nextKey = 'Fajr';
        nextDateTime = DateTime(
          now.year,
          now.month,
          now.day + 1,
          fajr.hour,
          fajr.minute,
        );
      }
    }

    if (nextKey == null || nextDateTime == null) {
      emit(state.copyWith(clearNextPrayer: true, nextPrayerCountdownSeconds: 0));
      return;
    }

    final diff = nextDateTime.difference(now).inSeconds.clamp(0, 86400 * 2);
    emit(
      state.copyWith(
        nextPrayerKey: nextKey,
        nextPrayerCountdownSeconds: diff,
      ),
    );
  }

  DateTime? _parseTodayTime(DateTime ref, String? raw) {
    final cleaned = ArabicTextUtils.cleanTime(raw);
    final parts = cleaned.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return DateTime(ref.year, ref.month, ref.day, h, m);
  }

  void _showToast(String msg) {
    emit(state.copyWith(toastMessage: msg, toastSeq: state.toastSeq + 1));
  }

  @override
  Future<void> close() async {
    _countdownTimer?.cancel();
    await _adhanSub?.cancel();
    if (_startCountdownTimer) {
      WidgetsBinding.instance.removeObserver(this);
    }
    return super.close();
  }
}
