import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class DeviceBatteryStatus {
  const DeviceBatteryStatus({
    required this.sdkInt,
    required this.manufacturer,
    required this.brand,
    required this.isIgnoringBatteryOptimizations,
  });

  final int sdkInt;
  final String manufacturer;
  final String brand;
  final bool isIgnoringBatteryOptimizations;

  String get manufacturerKey => '${manufacturer.toLowerCase()} ${brand.toLowerCase()}';
}

abstract interface class PrayerDeviceService {
  Future<DeviceBatteryStatus> getBatteryStatus();
  Future<bool> openBatteryOptimizationSettings();
}

class MethodChannelPrayerDeviceService implements PrayerDeviceService {
  static const MethodChannel _channel =
      MethodChannel('com.example.quran/prayer_device');

  @override
  Future<DeviceBatteryStatus> getBatteryStatus() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const DeviceBatteryStatus(
        sdkInt: 0,
        manufacturer: '',
        brand: '',
        isIgnoringBatteryOptimizations: true,
      );
    }
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>(
        'getDeviceBatteryInfo',
      );
      return DeviceBatteryStatus(
        sdkInt: (res?['sdkInt'] as num?)?.toInt() ?? 0,
        manufacturer: (res?['manufacturer'] as String?) ?? '',
        brand: (res?['brand'] as String?) ?? '',
        isIgnoringBatteryOptimizations:
            res?['isIgnoringBatteryOptimizations'] == true,
      );
    } catch (_) {
      return const DeviceBatteryStatus(
        sdkInt: 0,
        manufacturer: '',
        brand: '',
        isIgnoringBatteryOptimizations: true,
      );
    }
  }

  @override
  Future<bool> openBatteryOptimizationSettings() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      final opened = await _channel.invokeMethod<bool>(
        'openBatteryOptimizationSettings',
      );
      return opened ?? false;
    } catch (_) {
      return false;
    }
  }
}
