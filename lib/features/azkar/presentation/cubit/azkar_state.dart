import 'package:equatable/equatable.dart';

import '../../../../core/data/static_models.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../domain/models/azkar_category.dart';

class AzkarState extends Equatable {
  const AzkarState({
    this.isLoading = true,
    this.activeCategory = 'morning',
    this.catalog = const {},
    this.counts = const {},
    this.progressDate = '',
    this.summary = AzkarDailySummary.empty,
    this.toastMessage,
    this.toastSeq = 0,
  });

  final bool isLoading;
  final String activeCategory;
  final Map<String, List<DhikrItem>> catalog;
  final Map<String, int> counts;
  final String progressDate;
  final AzkarDailySummary summary;
  final String? toastMessage;
  final int toastSeq;

  List<DhikrItem> get activeItems => catalog[activeCategory] ?? const [];

  int countFor(String id) => counts[id] ?? 0;

  int get activeCompletedCount {
    var done = 0;
    for (final item in activeItems) {
      if (countFor(item.id) >= item.count) done++;
    }
    return done;
  }

  int get activeTotalCount => activeItems.length;

  double get activeProgressRatio => activeTotalCount == 0
      ? 0.0
      : (activeCompletedCount / activeTotalCount).clamp(0.0, 1.0);

  String get activeProgressLabel {
    final pct = (activeProgressRatio * 100).round();
    return '${arNum(activeCompletedCount)} / ${arNum(activeTotalCount)} مكتمل (${arNum(pct)}٪)';
  }

  String get activeCountLabel => '${arNum(activeTotalCount)} ذكرًا في هذا القسم';

  AzkarState copyWith({
    bool? isLoading,
    String? activeCategory,
    Map<String, List<DhikrItem>>? catalog,
    Map<String, int>? counts,
    String? progressDate,
    AzkarDailySummary? summary,
    String? toastMessage,
    int? toastSeq,
  }) {
    return AzkarState(
      isLoading: isLoading ?? this.isLoading,
      activeCategory: activeCategory ?? this.activeCategory,
      catalog: catalog ?? this.catalog,
      counts: counts ?? this.counts,
      progressDate: progressDate ?? this.progressDate,
      summary: summary ?? this.summary,
      toastMessage: toastMessage ?? this.toastMessage,
      toastSeq: toastSeq ?? this.toastSeq,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        activeCategory,
        catalog,
        counts,
        progressDate,
        summary,
        toastMessage,
        toastSeq,
      ];
}
