import 'package:equatable/equatable.dart';

import '../../domain/models/ayah.dart';
import '../../domain/models/surah.dart';

class ReaderAyahItem extends Equatable {
  const ReaderAyahItem({
    required this.ayah,
    required this.displayText,
    this.translationText,
  });

  final Ayah ayah;
  final String displayText;
  final String? translationText;

  @override
  List<Object?> get props => [ayah, displayText, translationText];
}

sealed class QuranReaderState extends Equatable {
  const QuranReaderState();

  @override
  List<Object?> get props => [];
}

final class QuranReaderLoading extends QuranReaderState {
  const QuranReaderLoading(this.surahNumber);

  final int surahNumber;

  @override
  List<Object?> get props => [surahNumber];
}

final class QuranReaderError extends QuranReaderState {
  const QuranReaderError({
    required this.surahNumber,
    required this.message,
  });

  final int surahNumber;
  final String message;

  @override
  List<Object?> get props => [surahNumber, message];
}

final class QuranReaderLoaded extends QuranReaderState {
  const QuranReaderLoaded({
    required this.surah,
    required this.items,
    required this.showBismillah,
    required this.selectedAyahNumber,
    required this.showTafsirOnTap,
    required this.translationEdition,
    this.scrollToAyahNumber,
    this.scrollRequestToken = 0,
    this.translationWarning,
  });

  final Surah surah;
  final List<ReaderAyahItem> items;
  final bool showBismillah;
  final int? selectedAyahNumber;
  final bool showTafsirOnTap;
  final String translationEdition;
  final int? scrollToAyahNumber;
  final int scrollRequestToken;
  final String? translationWarning;

  ReaderAyahItem? get selectedItem {
    if (selectedAyahNumber == null) return null;
    for (final item in items) {
      if (item.ayah.numberInSurah == selectedAyahNumber) return item;
    }
    return null;
  }

  QuranReaderLoaded copyWith({
    Surah? surah,
    List<ReaderAyahItem>? items,
    bool? showBismillah,
    int? selectedAyahNumber,
    bool clearSelection = false,
    bool? showTafsirOnTap,
    String? translationEdition,
    int? scrollToAyahNumber,
    int? scrollRequestToken,
    String? translationWarning,
    bool clearTranslationWarning = false,
  }) {
    return QuranReaderLoaded(
      surah: surah ?? this.surah,
      items: items ?? this.items,
      showBismillah: showBismillah ?? this.showBismillah,
      selectedAyahNumber: clearSelection
          ? null
          : (selectedAyahNumber ?? this.selectedAyahNumber),
      showTafsirOnTap: showTafsirOnTap ?? this.showTafsirOnTap,
      translationEdition: translationEdition ?? this.translationEdition,
      scrollToAyahNumber: scrollToAyahNumber ?? this.scrollToAyahNumber,
      scrollRequestToken: scrollRequestToken ?? this.scrollRequestToken,
      translationWarning: clearTranslationWarning
          ? null
          : (translationWarning ?? this.translationWarning),
    );
  }

  @override
  List<Object?> get props => [
        surah,
        items,
        showBismillah,
        selectedAyahNumber,
        showTafsirOnTap,
        translationEdition,
        scrollToAyahNumber,
        scrollRequestToken,
        translationWarning,
      ];
}
