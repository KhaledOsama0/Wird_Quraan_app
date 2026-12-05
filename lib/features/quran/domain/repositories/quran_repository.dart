import '../../../../core/utils/result.dart';
import '../models/ayah.dart';
import '../models/mushaf_page.dart';
import '../models/surah.dart';

abstract interface class QuranRepository {
  Future<Result<List<Surah>>> getSurahList();
  Future<Result<SurahDetail>> getSurah(int surahNumber, {String? edition});
  Future<Result<MushafPage>> getMushafPage(int pageNumber);
  Future<Result<List<QuranSearchMatch>>> searchQuran(String query);
}
