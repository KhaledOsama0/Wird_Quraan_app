import 'package:equatable/equatable.dart';

import '../../../../core/data/static_models.dart';
import '../../../../core/storage/prefs_models.dart';

class HomeState extends Equatable {
  const HomeState({
    this.isLoading = true,
    this.dailyVerses = const [],
    this.dailyVerseIndex = 0,
    this.lastRead,
    this.bookmark,
  });

  final bool isLoading;
  final List<DailyVerse> dailyVerses;
  final int dailyVerseIndex;
  final LastReadPosition? lastRead;
  final ReadingBookmark? bookmark;

  DailyVerse? get currentVerse => dailyVerses.isEmpty
      ? null
      : dailyVerses[dailyVerseIndex % dailyVerses.length];

  HomeState copyWith({
    bool? isLoading,
    List<DailyVerse>? dailyVerses,
    int? dailyVerseIndex,
    LastReadPosition? lastRead,
    ReadingBookmark? bookmark,
    bool clearLastRead = false,
    bool clearBookmark = false,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      dailyVerses: dailyVerses ?? this.dailyVerses,
      dailyVerseIndex: dailyVerseIndex ?? this.dailyVerseIndex,
      lastRead: clearLastRead ? null : (lastRead ?? this.lastRead),
      bookmark: clearBookmark ? null : (bookmark ?? this.bookmark),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        dailyVerses,
        dailyVerseIndex,
        lastRead,
        bookmark,
      ];
}
