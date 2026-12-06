import 'package:equatable/equatable.dart';

/// Ordered Adhkar chapter tabs ported verbatim from `#azkar-tabs` in `reference_web/index.html`.
class AzkarCategoryMeta extends Equatable {
  const AzkarCategoryMeta({
    required this.key,
    required this.label,
  });

  final String key;
  final String label;

  static const List<AzkarCategoryMeta> all = [
    AzkarCategoryMeta(key: 'morning', label: 'الصباح'),
    AzkarCategoryMeta(key: 'evening', label: 'المساء'),
    AzkarCategoryMeta(key: 'afterPrayer', label: 'بعد الصلاة'),
    AzkarCategoryMeta(key: 'sleep', label: 'النوم والاستيقاظ'),
    AzkarCategoryMeta(key: 'prayerInside', label: 'داخل الصلاة'),
    AzkarCategoryMeta(key: 'adhan', label: 'الأذان'),
    AzkarCategoryMeta(key: 'mosque', label: 'المسجد'),
    AzkarCategoryMeta(key: 'toilet', label: 'الخلاء'),
    AzkarCategoryMeta(key: 'wudu', label: 'الوضوء'),
    AzkarCategoryMeta(key: 'clothes', label: 'اللباس'),
    AzkarCategoryMeta(key: 'food', label: 'الطعام'),
    AzkarCategoryMeta(key: 'home', label: 'المنزل'),
    AzkarCategoryMeta(key: 'travel', label: 'السفر'),
    AzkarCategoryMeta(key: 'istikhara', label: 'الاستخارة'),
    AzkarCategoryMeta(key: 'ramadan', label: 'رمضان'),
    AzkarCategoryMeta(key: 'khatm', label: 'ختم القرآن'),
    AzkarCategoryMeta(key: 'general', label: 'أذكار متنوعة'),
  ];

  /// 12 situational dua/dhikr categories surfaced in Duas filter bar alongside `duas.json`.
  static const List<AzkarCategoryMeta> duaSituationCategories = [
    AzkarCategoryMeta(key: 'afterPrayer', label: 'بعد الصلاة'),
    AzkarCategoryMeta(key: 'prayerInside', label: 'داخل الصلاة'),
    AzkarCategoryMeta(key: 'adhan', label: 'الأذان'),
    AzkarCategoryMeta(key: 'mosque', label: 'المسجد'),
    AzkarCategoryMeta(key: 'toilet', label: 'الخلاء'),
    AzkarCategoryMeta(key: 'wudu', label: 'الوضوء'),
    AzkarCategoryMeta(key: 'clothes', label: 'اللباس'),
    AzkarCategoryMeta(key: 'food', label: 'الطعام'),
    AzkarCategoryMeta(key: 'home', label: 'المنزل'),
    AzkarCategoryMeta(key: 'travel', label: 'السفر'),
    AzkarCategoryMeta(key: 'istikhara', label: 'الاستخارة'),
    AzkarCategoryMeta(key: 'ramadan', label: 'رمضان'),
    AzkarCategoryMeta(key: 'khatm', label: 'ختم القرآن'),
  ];

  static String labelFor(String key) {
    for (final cat in all) {
      if (cat.key == key) return cat.label;
    }
    return key;
  }

  @override
  List<Object?> get props => [key, label];
}

/// Live summary of today's Azkar completion exposed for Home (Task 8) and Stats.
class AzkarDailySummary extends Equatable {
  const AzkarDailySummary({
    required this.date,
    required this.totalCompletedItems,
    required this.totalItems,
    required this.morningCompleted,
    required this.morningTotal,
    required this.eveningCompleted,
    required this.eveningTotal,
  });

  static const AzkarDailySummary empty = AzkarDailySummary(
    date: '',
    totalCompletedItems: 0,
    totalItems: 0,
    morningCompleted: 0,
    morningTotal: 0,
    eveningCompleted: 0,
    eveningTotal: 0,
  );

  final String date;
  final int totalCompletedItems;
  final int totalItems;
  final int morningCompleted;
  final int morningTotal;
  final int eveningCompleted;
  final int eveningTotal;

  double get ratio =>
      totalItems == 0 ? 0.0 : (totalCompletedItems / totalItems).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [
        date,
        totalCompletedItems,
        totalItems,
        morningCompleted,
        morningTotal,
        eveningCompleted,
        eveningTotal,
      ];
}
