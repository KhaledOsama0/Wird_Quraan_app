import '../../../../core/utils/result.dart';
import '../models/radio_station.dart';

/// Repository supplying curated live Islamic radio stations from MP3Quran.
abstract interface class RadioRepository {
  Future<Result<List<RadioStation>>> getRadios({bool forceRefresh = false});
}
