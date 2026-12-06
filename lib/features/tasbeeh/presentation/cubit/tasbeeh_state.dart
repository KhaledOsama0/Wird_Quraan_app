import 'package:equatable/equatable.dart';

import '../../../../core/utils/arabic_numbers.dart';

/// Preset dhikr phrases copied verbatim from `#dhikr-choice` in `reference_web/index.html`.
const List<String> kTasbeehPresets = [
  'سُبْحَانَ اللَّهِ',
  'الْحَمْدُ لِلَّهِ',
  'اللَّهُ أَكْبَرُ',
  'لَا إِلَهَ إِلَّا اللَّهُ',
  'أَسْتَغْفِرُ اللَّهَ',
  'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
  'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
  'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
];

class TasbeehState extends Equatable {
  const TasbeehState({
    this.count = 0,
    this.target = 33,
    this.selectedDhikr = 'سُبْحَانَ اللَّهِ',
    this.toastMessage,
    this.toastSeq = 0,
  });

  final int count;
  final int target;
  final String selectedDhikr;
  final String? toastMessage;
  final int toastSeq;

  /// Matches `renderTasbeeh()` progress math in `reference_web/app.js`:
  /// `(tasbeehCount % tasbeehTarget || (tasbeehCount > 0 ? tasbeehTarget : 0)) / tasbeehTarget`.
  double get ringProgress {
    if (target <= 0) return 0.0;
    final rem = count % target;
    final current = rem == 0 && count > 0 ? target : rem;
    return (current / target).clamp(0.0, 1.0);
  }

  String get targetSubtitle => target > 0 ? 'من ${arNum(target)}' : 'عدّ مفتوح';

  bool get justCompletedTarget => target > 0 && count > 0 && count % target == 0;

  TasbeehState copyWith({
    int? count,
    int? target,
    String? selectedDhikr,
    String? toastMessage,
    int? toastSeq,
  }) {
    return TasbeehState(
      count: count ?? this.count,
      target: target ?? this.target,
      selectedDhikr: selectedDhikr ?? this.selectedDhikr,
      toastMessage: toastMessage ?? this.toastMessage,
      toastSeq: toastSeq ?? this.toastSeq,
    );
  }

  @override
  List<Object?> get props => [
        count,
        target,
        selectedDhikr,
        toastMessage,
        toastSeq,
      ];
}
