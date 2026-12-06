import '../../../../core/utils/result.dart';
import '../models/prayer_day.dart';

abstract interface class PrayerRepository {
  Future<Result<PrayerDay>> getTimingsByCity({
    required String city,
    required String country,
    required int method,
    int school = 0,
    DateTime? date,
  });

  Future<Result<PrayerDay>> getTimingsByCoords({
    required double latitude,
    required double longitude,
    required int method,
    int school = 0,
    DateTime? date,
  });

  Future<Result<List<PrayerDay>>> getMonthTimingsByCity({
    required String city,
    required String country,
    required int method,
    int school = 0,
    required int year,
    required int month,
  });

  Future<Result<List<PrayerDay>>> getMonthTimingsByCoords({
    required double latitude,
    required double longitude,
    required int method,
    int school = 0,
    required int year,
    required int month,
  });

  Future<Result<QiblaDirection>> getQibla({
    required double latitude,
    required double longitude,
  });
}
