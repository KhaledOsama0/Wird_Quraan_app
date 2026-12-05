import 'package:equatable/equatable.dart';

import '../../../../core/storage/prefs_models.dart';
import '../../domain/models/surah.dart';

enum SurahFilter { all, meccan, medinan, favorites }

sealed class SurahIndexState extends Equatable {
  const SurahIndexState();

  @override
  List<Object?> get props => [];
}

final class SurahIndexLoading extends SurahIndexState {
  const SurahIndexLoading();
}

final class SurahIndexError extends SurahIndexState {
  const SurahIndexError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class SurahIndexLoaded extends SurahIndexState {
  const SurahIndexLoaded({
    required this.allSurahs,
    required this.filteredSurahs,
    required this.favorites,
    required this.filter,
    required this.query,
    this.selectedSurahNumber = 1,
    this.lastRead,
    this.bookmark,
  });

  final List<Surah> allSurahs;
  final List<Surah> filteredSurahs;
  final Set<int> favorites;
  final SurahFilter filter;
  final String query;
  final int selectedSurahNumber;
  final LastReadPosition? lastRead;
  final ReadingBookmark? bookmark;

  Surah? surahByNumber(int number) {
    for (final s in allSurahs) {
      if (s.number == number) return s;
    }
    return null;
  }

  /// Resolves the active resume position (`bookmark ?? lastRead`) matching `app.js`.
  ({int surahNumber, int ayahNumber, String surahName, bool isBookmark})?
      get resumePosition {
    if (bookmark != null) {
      final s = surahByNumber(bookmark!.surah);
      if (s != null) {
        return (
          surahNumber: s.number,
          ayahNumber: bookmark!.ayah,
          surahName: s.name,
          isBookmark: true,
        );
      }
    }
    if (lastRead != null) {
      final s = surahByNumber(lastRead!.surah);
      if (s != null) {
        return (
          surahNumber: s.number,
          ayahNumber: lastRead!.ayah,
          surahName: s.name,
          isBookmark: false,
        );
      }
    }
    return null;
  }

  SurahIndexLoaded copyWith({
    List<Surah>? allSurahs,
    List<Surah>? filteredSurahs,
    Set<int>? favorites,
    SurahFilter? filter,
    String? query,
    int? selectedSurahNumber,
    LastReadPosition? lastRead,
    ReadingBookmark? bookmark,
    bool clearLastRead = false,
    bool clearBookmark = false,
  }) {
    return SurahIndexLoaded(
      allSurahs: allSurahs ?? this.allSurahs,
      filteredSurahs: filteredSurahs ?? this.filteredSurahs,
      favorites: favorites ?? this.favorites,
      filter: filter ?? this.filter,
      query: query ?? this.query,
      selectedSurahNumber: selectedSurahNumber ?? this.selectedSurahNumber,
      lastRead: clearLastRead ? null : (lastRead ?? this.lastRead),
      bookmark: clearBookmark ? null : (bookmark ?? this.bookmark),
    );
  }

  @override
  List<Object?> get props => [
        allSurahs,
        filteredSurahs,
        favorites,
        filter,
        query,
        selectedSurahNumber,
        lastRead,
        bookmark,
      ];
}
