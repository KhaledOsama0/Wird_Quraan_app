import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/storage/prefs_models.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../../../core/utils/result.dart';
import '../../domain/models/ayah.dart';
import '../../domain/repositories/quran_repository.dart';
import 'quran_reader_state.dart';

/// Loads a surah for reading, handles Bismillah stripping, optional translation,
/// ayah selection, bookmarking, and automatic last-read persistence.
class QuranReaderCubit extends Cubit<QuranReaderState> {
  QuranReaderCubit({
    required this.quranRepository,
    required this.prefsService,
    this.onPrefsChanged,
  }) : super(const QuranReaderLoading(1));

  final QuranRepository quranRepository;
  final PrefsService prefsService;
  final void Function()? onPrefsChanged;

  int _requestId = 0;
  int _scrollToken = 0;

  Future<void> loadSurah(
    int surahNumber, {
    int? targetAyah,
    bool scrollToSaved = true,
  }) async {
    final targetSurah = surahNumber.clamp(1, 114);
    final req = ++_requestId;
    emit(QuranReaderLoading(targetSurah));

    final showTafsir = prefsService.getShowTafsir();
    final translationEdition = prefsService.getTranslation();

    final res = await quranRepository.getSurah(targetSurah);
    if (req != _requestId) return;

    switch (res) {
      case Failure<SurahDetail>(:final message):
        emit(QuranReaderError(surahNumber: targetSurah, message: message));
      case Success<SurahDetail>(:final data):
        List<Ayah> translatedAyahs = const [];
        String? translationWarning;
        if (translationEdition.isNotEmpty) {
          final trRes = await quranRepository.getSurah(
            targetSurah,
            edition: translationEdition,
          );
          if (req != _requestId) return;
          switch (trRes) {
            case Success<SurahDetail>(data: final trDetail):
              translatedAyahs = trDetail.ayahs;
            case Failure<SurahDetail>():
              translationWarning = AppStrings.translationLoadFailed;
          }
        }

        final items = <ReaderAyahItem>[];
        for (var i = 0; i < data.ayahs.length; i++) {
          final ayah = data.ayahs[i];
          final clean = ArabicTextUtils.stripLeadingBismillah(
            ayah.text,
            targetSurah,
            ayah.numberInSurah,
          );
          final trText = i < translatedAyahs.length
              ? translatedAyahs[i].text
              : null;
          items.add(
            ReaderAyahItem(
              ayah: ayah,
              displayText: clean.isNotEmpty ? clean : ayah.text,
              translationText: trText,
            ),
          );
        }

        final lastRead = prefsService.getLastRead();
        final restoredAyahNumber = targetAyah ??
            (lastRead != null && lastRead.surah == targetSurah
                ? lastRead.ayah.clamp(1, data.ayahs.length)
                : null);

        if (restoredAyahNumber == null && items.isNotEmpty) {
          await prefsService.setLastRead(
            LastReadPosition(
              surah: targetSurah,
              ayah: 1,
              page: items.first.ayah.page,
              source: 'reader',
            ),
          );
          onPrefsChanged?.call();
        } else if (targetAyah != null && items.isNotEmpty) {
          final found = items.firstWhere(
            (x) => x.ayah.numberInSurah == targetAyah,
            orElse: () => items.first,
          );
          await prefsService.setLastRead(
            LastReadPosition(
              surah: targetSurah,
              ayah: found.ayah.numberInSurah,
              page: found.ayah.page,
              source: 'reader',
            ),
          );
          onPrefsChanged?.call();
        }

        final shouldScroll = scrollToSaved && restoredAyahNumber != null;
        if (shouldScroll) {
          _scrollToken++;
        }

        emit(
          QuranReaderLoaded(
            surah: data.surah,
            items: items,
            showBismillah: targetSurah != 1 && targetSurah != 9,
            selectedAyahNumber: restoredAyahNumber,
            showTafsirOnTap: showTafsir,
            translationEdition: translationEdition,
            scrollToAyahNumber: shouldScroll ? restoredAyahNumber : null,
            scrollRequestToken: _scrollToken,
            translationWarning: translationWarning,
          ),
        );
    }
  }

  Future<void> selectAyah(int? ayahNumber) async {
    final current = state;
    if (current is! QuranReaderLoaded) return;
    if (ayahNumber == null) {
      emit(current.copyWith(clearSelection: true));
      return;
    }

    ReaderAyahItem? item;
    for (final candidate in current.items) {
      if (candidate.ayah.numberInSurah == ayahNumber) {
        item = candidate;
        break;
      }
    }
    if (item == null) return;

    emit(current.copyWith(selectedAyahNumber: ayahNumber));
    await prefsService.setLastRead(
      LastReadPosition(
        surah: current.surah.number,
        ayah: item.ayah.numberInSurah,
        page: item.ayah.page,
        source: 'reader',
      ),
    );
    onPrefsChanged?.call();
  }

  Future<void> setShowTafsirOnTap(bool value) async {
    await prefsService.setShowTafsir(value);
    final current = state;
    if (current is QuranReaderLoaded) {
      emit(current.copyWith(showTafsirOnTap: value));
    }
  }

  Future<void> setTranslationEdition(String edition) async {
    await prefsService.setTranslation(edition);
    final current = state;
    if (current is QuranReaderLoaded) {
      await loadSurah(
        current.surah.number,
        targetAyah: current.selectedAyahNumber,
        scrollToSaved: false,
      );
    }
  }

  Future<String?> saveBookmarkForSelected() async {
    final current = state;
    if (current is! QuranReaderLoaded) return null;
    final item = current.selectedItem ??
        (current.items.isNotEmpty ? current.items.first : null);
    if (item == null) return null;

    await prefsService.setBookmark(
      ReadingBookmark(
        surah: current.surah.number,
        ayah: item.ayah.numberInSurah,
        page: item.ayah.page,
        source: 'reader',
      ),
    );
    onPrefsChanged?.call();
    return '${AppStrings.bookmarkSavedPrefix}: ${current.surah.name} · الآية ${arNum(item.ayah.numberInSurah)}';
  }

  String buildCopyAyahText(ReaderAyahItem item) {
    return '${item.displayText} ﴿${arNum(item.ayah.numberInSurah)}﴾';
  }

  String buildShareAyahText(ReaderAyahItem item) {
    final current = state;
    final surahName =
        current is QuranReaderLoaded ? current.surah.name : '';
    return '${item.displayText} ﴿${arNum(item.ayah.numberInSurah)}﴾\n$surahName\n— ${AppStrings.appName}';
  }

  String? buildCopySurahText() {
    final current = state;
    if (current is! QuranReaderLoaded || current.items.isEmpty) return null;
    final body = current.items
        .map((x) => '${x.displayText} ﴿${arNum(x.ayah.numberInSurah)}﴾')
        .join(' ');
    return '${current.surah.name}\n$body';
  }
}
