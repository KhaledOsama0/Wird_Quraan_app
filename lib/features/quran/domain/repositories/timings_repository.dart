import '../../../../core/utils/result.dart';
import '../models/ayah_timing.dart';

abstract interface class TimingsRepository {
  Future<Result<List<TimingRead>>> getTimingReads();
  Future<Result<SurahTimings?>> getSurahTimings(
    String reciterId,
    int surahNumber,
  );
}
