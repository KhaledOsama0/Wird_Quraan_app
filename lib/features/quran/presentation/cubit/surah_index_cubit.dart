import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/storage/prefs_service.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../../../core/utils/result.dart';
import '../../domain/models/surah.dart';
import '../../domain/repositories/quran_repository.dart';
import 'surah_index_state.dart';

/// Manages the 114-surah index, search/filtering, favorites, and last-read card.
class SurahIndexCubit extends Cubit<SurahIndexState> {
  SurahIndexCubit({
    required this.quranRepository,
    required this.prefsService,
  }) : super(const SurahIndexLoading());

  final QuranRepository quranRepository;
  final PrefsService prefsService;

  Future<void> load() async {
    emit(const SurahIndexLoading());
    final res = await quranRepository.getSurahList();
    switch (res) {
      case Success<List<Surah>>(:final data):
        final favorites = prefsService.getFavorites().toSet();
        final lastRead = prefsService.getLastRead();
        final bookmark = prefsService.getBookmark();
        final initialSurah = (lastRead != null &&
                lastRead.surah >= 1 &&
                lastRead.surah <= 114)
            ? lastRead.surah
            : 1;
        emit(
          SurahIndexLoaded(
            allSurahs: data,
            filteredSurahs: data,
            favorites: favorites,
            filter: SurahFilter.all,
            query: '',
            selectedSurahNumber: initialSurah,
            lastRead: lastRead,
            bookmark: bookmark,
          ),
        );
      case Failure<List<Surah>>(:final message):
        emit(SurahIndexError(message));
    }
  }

  void setSearchQuery(String query) {
    final current = state;
    if (current is! SurahIndexLoaded) return;
    final filtered = _applyFilters(
      current.allSurahs,
      current.favorites,
      current.filter,
      query,
    );
    emit(current.copyWith(query: query, filteredSurahs: filtered));
  }

  void setFilter(SurahFilter filter) {
    final current = state;
    if (current is! SurahIndexLoaded) return;
    final filtered = _applyFilters(
      current.allSurahs,
      current.favorites,
      filter,
      current.query,
    );
    emit(current.copyWith(filter: filter, filteredSurahs: filtered));
  }

  void selectSurah(int surahNumber) {
    final current = state;
    if (current is! SurahIndexLoaded) return;
    emit(current.copyWith(selectedSurahNumber: surahNumber));
  }

  Future<bool> toggleFavorite(int surahNumber) async {
    final current = state;
    final nextFavs = current is SurahIndexLoaded
        ? {...current.favorites}
        : prefsService.getFavorites().toSet();

    final bool added;
    if (nextFavs.contains(surahNumber)) {
      nextFavs.remove(surahNumber);
      added = false;
    } else {
      nextFavs.add(surahNumber);
      added = true;
    }

    await prefsService.setFavorites(nextFavs.toList()..sort());

    if (current is SurahIndexLoaded) {
      final filtered = _applyFilters(
        current.allSurahs,
        nextFavs,
        current.filter,
        current.query,
      );
      emit(current.copyWith(favorites: nextFavs, filteredSurahs: filtered));
    }
    return added;
  }

  void refreshPrefs() {
    final current = state;
    if (current is! SurahIndexLoaded) return;
    final lastRead = prefsService.getLastRead();
    final bookmark = prefsService.getBookmark();
    final favorites = prefsService.getFavorites().toSet();
    final filtered = _applyFilters(
      current.allSurahs,
      favorites,
      current.filter,
      current.query,
    );
    emit(
      current.copyWith(
        favorites: favorites,
        filteredSurahs: filtered,
        lastRead: lastRead,
        bookmark: bookmark,
      ),
    );
  }

  List<Surah> _applyFilters(
    List<Surah> all,
    Set<int> favorites,
    SurahFilter filter,
    String rawQuery,
  ) {
    final q = ArabicTextUtils.normalize(rawQuery);
    return all.where((s) {
      final typeOk = switch (filter) {
        SurahFilter.all => true,
        SurahFilter.meccan => s.isMeccan,
        SurahFilter.medinan => !s.isMeccan,
        SurahFilter.favorites => favorites.contains(s.number),
      };
      if (!typeOk) return false;
      if (q.isEmpty) return true;
      return ArabicTextUtils.normalize('${s.name} ${s.englishName} ${s.number}')
          .contains(q);
    }).toList(growable: false);
  }
}
