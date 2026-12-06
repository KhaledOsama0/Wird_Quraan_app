import 'package:geolocator/geolocator.dart';

import '../../../../core/constants/app_strings.dart';

enum LocationLookupStatus {
  success,
  serviceDisabled,
  denied,
  deniedForever,
  error,
}

class LocationLookupResult {
  const LocationLookupResult({
    required this.status,
    this.latitude,
    this.longitude,
    this.errorMessage,
  });

  final LocationLookupStatus status;
  final double? latitude;
  final double? longitude;
  final String? errorMessage;

  bool get isSuccess =>
      status == LocationLookupStatus.success &&
      latitude != null &&
      longitude != null;
}

abstract interface class PrayerLocationService {
  Future<LocationLookupResult> requestCurrentPosition();
  Future<void> openAppSettings();
  Future<void> openLocationSettings();
}

/// On-demand GPS location service. NEVER called automatically at app launch.
class GeolocatorPrayerLocationService implements PrayerLocationService {
  @override
  Future<LocationLookupResult> requestCurrentPosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationLookupResult(
          status: LocationLookupStatus.serviceDisabled,
          errorMessage: AppStrings.prayerLocationServiceDisabled,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationLookupResult(
            status: LocationLookupStatus.denied,
            errorMessage: AppStrings.prayerLocationDenied,
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationLookupResult(
          status: LocationLookupStatus.deniedForever,
          errorMessage: AppStrings.prayerLocationDeniedForever,
        );
      }

      try {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 12),
          ),
        );
        return LocationLookupResult(
          status: LocationLookupStatus.success,
          latitude: pos.latitude,
          longitude: pos.longitude,
        );
      } catch (_) {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) {
          return LocationLookupResult(
            status: LocationLookupStatus.success,
            latitude: last.latitude,
            longitude: last.longitude,
          );
        }
        return const LocationLookupResult(
          status: LocationLookupStatus.error,
          errorMessage: 'تعذر تحديد موقعك. أدخل المدينة يدويًا.',
        );
      }
    } catch (_) {
      return const LocationLookupResult(
        status: LocationLookupStatus.error,
        errorMessage: 'تعذر تحديد موقعك. أدخل المدينة يدويًا.',
      );
    }
  }

  @override
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  @override
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }
}
