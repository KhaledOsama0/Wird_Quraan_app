import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/static_data_loader.dart';
import '../../../../core/storage/prefs_service.dart';
import 'home_state.dart';

/// Controller for `#home` daily verse selection (`renderDailyVerse`) and
/// live reading position / bookmark resume cards.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required this.staticDataLoader,
    required this.prefsService,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(
          HomeState(
            lastRead: prefsService.getLastRead(),
            bookmark: prefsService.getBookmark(),
          ),
        );

  final StaticDataLoader staticDataLoader;
  final PrefsService prefsService;
  final DateTime Function() _clock;

  Future<void> init() async {
    final verses = await staticDataLoader.loadDailyVerses();
    if (isClosed) return;
    final dayEpoch = _clock().millisecondsSinceEpoch ~/ 86400000;
    final idx = verses.isEmpty ? 0 : dayEpoch % verses.length;
    emit(
      state.copyWith(
        isLoading: false,
        dailyVerses: verses,
        dailyVerseIndex: idx,
        lastRead: prefsService.getLastRead(),
        bookmark: prefsService.getBookmark(),
      ),
    );
  }

  void nextDailyVerse() {
    if (state.dailyVerses.isEmpty) return;
    emit(
      state.copyWith(
        dailyVerseIndex: (state.dailyVerseIndex + 1) % state.dailyVerses.length,
      ),
    );
  }

  void refreshReadingState() {
    final lr = prefsService.getLastRead();
    final bm = prefsService.getBookmark();
    if (lr != state.lastRead || bm != state.bookmark) {
      emit(
        state.copyWith(
          lastRead: lr,
          clearLastRead: lr == null,
          bookmark: bm,
          clearBookmark: bm == null,
        ),
      );
    }
  }
}
