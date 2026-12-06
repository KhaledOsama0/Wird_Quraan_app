import 'package:adhan_dart/adhan_dart.dart' as adhan;

import '../../../../core/utils/arabic_text_utils.dart';
import '../../domain/models/prayer_day.dart';

/// Pure local prayer and Qibla calculator powered by `adhan_dart` for
/// offline/un-cached fallback scenarios.
abstract final class AdhanLocalCalculator {
  static adhan.CalculationParameters parametersForMethod({
    required int method,
    required int school,
  }) {
    final adhan.CalculationParameters params;
    switch (method) {
      case 1:
        params = adhan.CalculationMethodParameters.karachi();
      case 2:
        params = adhan.CalculationMethodParameters.northAmerica();
      case 3:
        params = adhan.CalculationMethodParameters.muslimWorldLeague();
      case 4:
        params = adhan.CalculationMethodParameters.ummAlQura();
      case 8:
        params = adhan.CalculationMethodParameters.gulfRegion();
      case 9:
        params = adhan.CalculationMethodParameters.kuwait();
      case 10:
        params = adhan.CalculationMethodParameters.qatar();
      case 16:
        params = adhan.CalculationMethodParameters.dubai();
      case 5:
      default:
        params = adhan.CalculationMethodParameters.egyptian();
    }
    params.madhab = school == 1 ? adhan.Madhab.hanafi : adhan.Madhab.shafi;
    return params;
  }

  static PrayerDay computeDay({
    required double latitude,
    required double longitude,
    required DateTime date,
    required int method,
    int school = 0,
  }) {
    final localDay = DateTime(date.year, date.month, date.day);
    final coords = adhan.Coordinates(latitude, longitude);
    final params = parametersForMethod(method: method, school: school);
    final times = adhan.PrayerTimes(
      date: localDay,
      coordinates: coords,
      calculationParameters: params,
      precision: false,
    );

    String fmt(DateTime dt) {
      final local = dt.toLocal();
      final hh = local.hour.toString().padLeft(2, '0');
      final mm = local.minute.toString().padLeft(2, '0');
      return '$hh:$mm';
    }

    final option = CalculationMethodOption.byId(method);
    return PrayerDay(
      timings: {
        'Fajr': fmt(times.fajr),
        'Sunrise': fmt(times.sunrise),
        'Dhuhr': fmt(times.dhuhr),
        'Asr': fmt(times.asr),
        'Maghrib': fmt(times.maghrib),
        'Isha': fmt(times.isha),
      },
      hijriDate: '',
      readableDate: ArabicTextUtils.alAdhanDate(localDay),
      methodName: '${option.nameAr} (حساب محلي)',
      gregorianDateKey: ArabicTextUtils.alAdhanDate(localDay),
      latitude: latitude,
      longitude: longitude,
      isLocalFallback: true,
    );
  }

  static QiblaDirection computeQibla({
    required double latitude,
    required double longitude,
  }) {
    final angle = adhan.Qibla.qibla(adhan.Coordinates(latitude, longitude));
    return QiblaDirection(
      latitude: latitude,
      longitude: longitude,
      direction: angle,
    );
  }
}
