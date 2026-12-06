import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/storage/prefs_models.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import 'khatma_state.dart';

class _KhatmaUndoEntry {
  const _KhatmaUndoEntry({
    required this.progress,
    required this.weeklyHistory,
  });

  final KhatmaProgress progress;
  final Map<String, int> weeklyHistory;
}

/// Controller for `#khatma` matching `renderKhatma`, `addKhatmaPages`, and
/// `KEYS.khatma` JSON shape in `reference_web/app.js`.
class KhatmaCubit extends Cubit<KhatmaState> {
  KhatmaCubit({
    required this.prefsService,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(_initialState(prefsService));

  static KhatmaState _initialState(PrefsService prefs) {
    final p = prefs.getKhatmaProgress();
    final history = prefs.getKhatmaWeeklyHistory();
    return KhatmaState(
      days: p.days <= 0 ? 30 : p.days,
      pages: p.pages.clamp(0, 604),
      daily: p.daily,
      date: p.date,
      weeklyHistory: Map<String, int>.unmodifiable(history),
    );
  }

  final PrefsService prefsService;
  final DateTime Function() _clock;
  final List<_KhatmaUndoEntry> _undoStack = [];

  void reload() {
    _undoStack.clear();
    emit(_initialState(prefsService));
  }

  Future<void> setPlanDays(int days) async {
    final normalized = kKhatmaPlanDurations.contains(days) ? days : 30;
    final nextProgress = KhatmaProgress(
      days: normalized,
      pages: state.clampedPages,
      daily: state.daily,
      date: state.date.isNotEmpty
          ? state.date
          : ArabicTextUtils.localDate(_clock()),
    );
    await prefsService.setKhatmaProgress(nextProgress);
    if (isClosed) return;
    emit(state.copyWith(days: normalized));
  }

  Future<void> addKhatmaPages(int addCount) async {
    if (addCount <= 0) {
      emit(
        state.copyWith(
          toastMessage: AppStrings.khatmaInvalidPagesToast,
          toastSeq: state.toastSeq + 1,
        ),
      );
      return;
    }

    final prevProgress = KhatmaProgress(
      days: state.days,
      pages: state.clampedPages,
      daily: state.daily,
      date: state.date,
    );
    _undoStack.add(
      _KhatmaUndoEntry(
        progress: prevProgress,
        weeklyHistory: Map<String, int>.from(state.weeklyHistory),
      ),
    );
    if (_undoStack.length > 20) {
      _undoStack.removeAt(0);
    }

    final today = ArabicTextUtils.localDate(_clock());
    final nextPages = (state.clampedPages + addCount).clamp(0, 604);
    final actualDelta = nextPages - state.clampedPages;
    final nextHistory = Map<String, int>.from(state.weeklyHistory);
    nextHistory[today] = (nextHistory[today] ?? 0) + actualDelta;
    _pruneOldHistory(nextHistory);

    final nextProgress = KhatmaProgress(
      days: state.days,
      pages: nextPages,
      daily: addCount,
      date: today,
    );
    await prefsService.setKhatmaProgress(nextProgress);
    await prefsService.setKhatmaWeeklyHistory(nextHistory);
    if (isClosed) return;

    emit(
      state.copyWith(
        pages: nextPages,
        daily: addCount,
        date: today,
        weeklyHistory: Map<String, int>.unmodifiable(nextHistory),
        canUndo: _undoStack.isNotEmpty,
        toastMessage: 'تمت إضافة ${arNum(addCount)} صفحة إلى ختمتك.',
        toastSeq: state.toastSeq + 1,
      ),
    );
  }

  Future<void> undoLastAdd() async {
    if (_undoStack.isEmpty) return;
    final last = _undoStack.removeLast();
    await prefsService.setKhatmaProgress(last.progress);
    await prefsService.setKhatmaWeeklyHistory(last.weeklyHistory);
    if (isClosed) return;

    emit(
      state.copyWith(
        days: last.progress.days,
        pages: last.progress.pages,
        daily: last.progress.daily,
        date: last.progress.date,
        weeklyHistory: Map<String, int>.unmodifiable(last.weeklyHistory),
        canUndo: _undoStack.isNotEmpty,
        toastMessage: AppStrings.khatmaUndoToast,
        toastSeq: state.toastSeq + 1,
      ),
    );
  }

  Future<void> resetPlan() async {
    _undoStack.clear();
    final today = ArabicTextUtils.localDate(_clock());
    final resetProgress = KhatmaProgress(
      days: state.days,
      pages: 0,
      daily: 0,
      date: today,
    );
    await prefsService.setKhatmaProgress(resetProgress);
    if (isClosed) return;

    emit(
      state.copyWith(
        pages: 0,
        daily: 0,
        date: today,
        canUndo: false,
        toastMessage: AppStrings.khatmaResetToast,
        toastSeq: state.toastSeq + 1,
      ),
    );
  }

  void _pruneOldHistory(Map<String, int> history) {
    final cutoff = _clock().subtract(const Duration(days: 14));
    final cutoffStr = ArabicTextUtils.localDate(cutoff);
    history.removeWhere((k, _) => k.compareTo(cutoffStr) < 0);
  }
}
