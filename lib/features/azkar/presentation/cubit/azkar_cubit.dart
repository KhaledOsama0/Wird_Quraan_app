import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/data/static_data_loader.dart';
import '../../../../core/data/static_models.dart';
import '../../../../core/storage/prefs_models.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../domain/models/azkar_category.dart';
import 'azkar_state.dart';

/// Controller for `#azkar` matching `renderAdhkar`, `resetAdhkarIfNewDay`,
/// and `updateAzkarProgressUI` in `reference_web/app.js`.
class AzkarCubit extends Cubit<AzkarState> with WidgetsBindingObserver {
  AzkarCubit({
    required this.staticDataLoader,
    required this.prefsService,
    DateTime Function()? clock,
    this.observeLifecycle = true,
  })  : _clock = clock ?? DateTime.now,
        super(const AzkarState()) {
    if (observeLifecycle) {
      WidgetsBinding.instance.addObserver(this);
    }
  }

  final StaticDataLoader staticDataLoader;
  final PrefsService prefsService;
  final DateTime Function() _clock;
  final bool observeLifecycle;

  Timer? _midnightTimer;

  Future<void> init() async {
    final catalog = await staticDataLoader.loadAdhkar();
    if (isClosed) return;
    final progress = await _loadAndResetIfNewDay();
    if (isClosed) return;
    emit(
      state.copyWith(
        isLoading: false,
        catalog: catalog,
        counts: Map<String, int>.unmodifiable(progress.counts),
        progressDate: progress.date,
        summary: _computeSummary(catalog, progress.date, progress.counts),
      ),
    );
    _scheduleMidnightReset();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(checkNewDayAndRefresh());
    }
  }

  void _scheduleMidnightReset() {
    if (!observeLifecycle) return;
    _midnightTimer?.cancel();
    final now = _clock();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1, 0, 0, 2);
    final delay = nextMidnight.difference(now);
    _midnightTimer = Timer(delay, () {
      if (!isClosed) {
        unawaited(checkNewDayAndRefresh());
      }
    });
  }

  Future<void> checkNewDayAndRefresh() async {
    final today = ArabicTextUtils.localDate(_clock());
    final saved = prefsService.getAdhkarProgress();
    if (saved.date != today || state.progressDate != today) {
      final reset = AdhkarProgress(date: today, counts: const {});
      await prefsService.setAdhkarProgress(reset);
      if (isClosed) return;
      emit(
        state.copyWith(
          counts: const {},
          progressDate: today,
          summary: _computeSummary(state.catalog, today, const {}),
          toastMessage: AppStrings.azkarDayResetToast,
          toastSeq: state.toastSeq + 1,
        ),
      );
      _scheduleMidnightReset();
    } else if (!isClosed) {
      emit(
        state.copyWith(
          counts: Map<String, int>.unmodifiable(saved.counts),
          progressDate: saved.date,
          summary: _computeSummary(state.catalog, saved.date, saved.counts),
        ),
      );
    }
  }

  Future<AdhkarProgress> _loadAndResetIfNewDay() async {
    final today = ArabicTextUtils.localDate(_clock());
    final saved = prefsService.getAdhkarProgress();
    if (saved.date != today) {
      final fresh = AdhkarProgress(date: today, counts: const {});
      await prefsService.setAdhkarProgress(fresh);
      return fresh;
    }
    return saved;
  }

  Future<void> selectCategory(String categoryKey) async {
    await checkNewDayAndRefresh();
    if (isClosed) return;
    emit(state.copyWith(activeCategory: categoryKey));
  }

  Future<void> incrementDhikr(DhikrItem item) async {
    await checkNewDayAndRefresh();
    if (isClosed) return;

    final current = state.counts[item.id] ?? 0;
    if (current >= item.count) return;

    final nextVal = (current + 1).clamp(0, item.count);
    final updated = Map<String, int>.from(state.counts)..[item.id] = nextVal;
    final today = ArabicTextUtils.localDate(_clock());
    await prefsService.setAdhkarProgress(
      AdhkarProgress(date: today, counts: updated),
    );
    if (isClosed) return;

    final completed = nextVal >= item.count;
    if (completed) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }

    emit(
      state.copyWith(
        counts: Map<String, int>.unmodifiable(updated),
        progressDate: today,
        summary: _computeSummary(state.catalog, today, updated),
        toastMessage: completed ? AppStrings.azkarItemCompletedToast : null,
        toastSeq: completed ? state.toastSeq + 1 : state.toastSeq,
      ),
    );
  }

  Future<void> completeDhikr(DhikrItem item) async {
    await checkNewDayAndRefresh();
    if (isClosed) return;

    final updated = Map<String, int>.from(state.counts)
      ..[item.id] = item.count;
    final today = ArabicTextUtils.localDate(_clock());
    await prefsService.setAdhkarProgress(
      AdhkarProgress(date: today, counts: updated),
    );
    if (isClosed) return;

    HapticFeedback.mediumImpact();
    emit(
      state.copyWith(
        counts: Map<String, int>.unmodifiable(updated),
        progressDate: today,
        summary: _computeSummary(state.catalog, today, updated),
        toastMessage: AppStrings.azkarItemMarkedDoneToast,
        toastSeq: state.toastSeq + 1,
      ),
    );
  }

  Future<void> resetActiveCategory() async {
    await checkNewDayAndRefresh();
    if (isClosed) return;

    final updated = Map<String, int>.from(state.counts);
    for (final item in state.activeItems) {
      updated.remove(item.id);
    }
    final today = ArabicTextUtils.localDate(_clock());
    await prefsService.setAdhkarProgress(
      AdhkarProgress(date: today, counts: updated),
    );
    if (isClosed) return;

    emit(
      state.copyWith(
        counts: Map<String, int>.unmodifiable(updated),
        progressDate: today,
        summary: _computeSummary(state.catalog, today, updated),
        toastMessage: AppStrings.azkarResetCategoryToast,
        toastSeq: state.toastSeq + 1,
      ),
    );
  }

  static AzkarDailySummary _computeSummary(
    Map<String, List<DhikrItem>> catalog,
    String date,
    Map<String, int> counts,
  ) {
    var totalDone = 0;
    var totalAll = 0;
    var morningDone = 0;
    var morningAll = 0;
    var eveningDone = 0;
    var eveningAll = 0;

    for (final entry in catalog.entries) {
      final items = entry.value;
      totalAll += items.length;
      var catDone = 0;
      for (final item in items) {
        if ((counts[item.id] ?? 0) >= item.count) {
          catDone++;
        }
      }
      totalDone += catDone;
      if (entry.key == 'morning') {
        morningAll = items.length;
        morningDone = catDone;
      } else if (entry.key == 'evening') {
        eveningAll = items.length;
        eveningDone = catDone;
      }
    }

    return AzkarDailySummary(
      date: date,
      totalCompletedItems: totalDone,
      totalItems: totalAll,
      morningCompleted: morningDone,
      morningTotal: morningAll,
      eveningCompleted: eveningDone,
      eveningTotal: eveningAll,
    );
  }

  @override
  Future<void> close() {
    _midnightTimer?.cancel();
    if (observeLifecycle) {
      WidgetsBinding.instance.removeObserver(this);
    }
    return super.close();
  }
}
