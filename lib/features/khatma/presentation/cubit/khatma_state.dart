import 'package:equatable/equatable.dart';

import '../../../../core/utils/arabic_numbers.dart';

const List<int> kKhatmaPlanDurations = [15, 30, 60, 90];

class KhatmaState extends Equatable {
  const KhatmaState({
    this.days = 30,
    this.pages = 0,
    this.daily = 0,
    this.date = '',
    this.weeklyHistory = const {},
    this.canUndo = false,
    this.toastMessage,
    this.toastSeq = 0,
  });

  final int days;
  final int pages;
  final int daily;
  final String date;
  final Map<String, int> weeklyHistory;
  final bool canUndo;
  final String? toastMessage;
  final int toastSeq;

  int get clampedPages => pages.clamp(0, 604);

  int get remainingPages => (604 - clampedPages).clamp(0, 604);

  int get dailyTargetPages => (604 / (days <= 0 ? 30 : days)).ceil();

  int get daysRemaining =>
      remainingPages == 0 ? 0 : (remainingPages / dailyTargetPages).ceil();

  double get progressRatio => (clampedPages / 604.0).clamp(0.0, 1.0);

  int get percentRounded => (progressRatio * 100).round();

  bool get isCompleted => clampedPages >= 604;

  String get dailyTargetLabel =>
      '${arNum(dailyTargetPages)} صفحة يوميًا تقريبًا';

  String get percentLabel => '${arNum(percentRounded)}٪';

  String get pagesLabel => '${arNum(clampedPages)} من ٦٠٤ صفحة';

  String get remainingLabel => 'المتبقي: ${arNum(remainingPages)} صفحة';

  String get daysRemainingLabel => isCompleted
      ? 'اكتملت الختمة!'
      : 'المتبقي بالوتيرة الحالية: ${arNum(daysRemaining)} يومًا';

  KhatmaState copyWith({
    int? days,
    int? pages,
    int? daily,
    String? date,
    Map<String, int>? weeklyHistory,
    bool? canUndo,
    String? toastMessage,
    int? toastSeq,
  }) {
    return KhatmaState(
      days: days ?? this.days,
      pages: pages ?? this.pages,
      daily: daily ?? this.daily,
      date: date ?? this.date,
      weeklyHistory: weeklyHistory ?? this.weeklyHistory,
      canUndo: canUndo ?? this.canUndo,
      toastMessage: toastMessage ?? this.toastMessage,
      toastSeq: toastSeq ?? this.toastSeq,
    );
  }

  @override
  List<Object?> get props => [
        days,
        pages,
        daily,
        date,
        weeklyHistory,
        canUndo,
        toastMessage,
        toastSeq,
      ];
}
