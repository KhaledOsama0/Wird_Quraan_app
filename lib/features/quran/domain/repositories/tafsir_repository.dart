import '../../../../core/utils/result.dart';
import '../models/mushaf_page.dart';

abstract interface class TafsirRepository {
  Future<Result<TafsirEntry>> getAyahTafsir(int surahNumber, int ayahNumber);
}
