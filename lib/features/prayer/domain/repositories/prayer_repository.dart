import '../../../../core/utils/result.dart';
import '../models/prayer_day.dart';

abstract interface class PrayerRepository {
  Future<Result<PrayerDay>> getTimingsByCity({
    required String city,
    required String country,
    required int method,
    DateTime? date,
  });

  Future<Result<PrayerDay>> getTimingsByCoords({
    required double latitude,
    required double longitude,
    required int method,
    DateTime? date,
  });

  Future<Result<QiblaDirection>> getQibla({
    required double latitude,
    required double longitude,
  });
}
