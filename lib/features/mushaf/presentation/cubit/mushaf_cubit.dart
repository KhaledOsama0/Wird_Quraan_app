import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/storage/prefs_models.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/utils/result.dart';
import '../../../quran/domain/models/ayah.dart';
import '../../../quran/domain/models/mushaf_page.dart';
import '../../../quran/domain/repositories/quran_repository.dart';
import '../../domain/mushaf_metadata.dart';
import 'mushaf_state.dart';

/// Manages the 604-page Mushaf reader: page caching & `±2` prefetching,
/// last opened page persistence, ayah selection, bookmarking, and copy/share.
class MushafCubit extends Cubit<MushafState> {
  MushafCubit({
    required this.quranRepository,
    required this.prefsService,
    this.onPrefsChanged,
  }) : super(
          MushafState(
            currentPage: _resolveInitialPage(prefsService),
            bookmark: prefsService.getBookmark(),
          ),
        );

  final QuranRepository quranRepository;
  final PrefsService prefsService;
  final void Function()? onPrefsChanged;

  final Set<int> _inFlightPages = {};
  int? _pendingFocusSurah;
  int? _pendingFocusAyah;
  int? _pendingFocusPage;

  static int _resolveInitialPage(PrefsService prefs) {
    final last = prefs.getMushafLastPage();
    final bm = prefs.getBookmark()?.page;
    return (last ?? bm ?? 1).clamp(1, MushafMetadata.totalPages);
  }

  /// Initializes the Mushaf on [initialPage] (or persisted last page / bookmark),
  /// optionally selecting a target ayah on arrival.
  Future<void> init({
    int? initialPage,
    int? focusSurah,
    int? focusAyah,
  }) async {
    final bookmark = prefsService.getBookmark();
    final targetPage = (initialPage ??
            prefsService.getMushafLastPage() ??
            bookmark?.page ??
            1)
        .clamp(1, MushafMetadata.totalPages);

    if (focusSurah != null && focusAyah != null) {
      _pendingFocusPage = targetPage;
      _pendingFocusSurah = focusSurah;
      _pendingFocusAyah = focusAyah;
    }

    final changedPage = targetPage != state.currentPage;
    emit(
      state.copyWith(
        currentPage: targetPage,
        bookmark: bookmark,
        jumpToken: changedPage ? state.jumpToken + 1 : state.jumpToken,
      ),
    );
    await prefsService.setMushafLastPage(targetPage);
    await _ensurePageLoaded(targetPage, isPrimary: true);
    _prefetchAround(targetPage);
  }

  /// Called by [PageView.onPageChanged] or programmatic navigation.
  Future<void> onPageChanged(int pageNumber) async {
    final page = pageNumber.clamp(1, MushafMetadata.totalPages);
    if (page == state.currentPage && state.pages.containsKey(page)) {
      _prefetchAround(page);
      return;
    }

    final clearSelection =
        state.selectedAyah != null && state.selectedAyah!.page != page;
    if (_pendingFocusPage != null && _pendingFocusPage != page) {
      _clearPendingFocus();
    }

    emit(
      state.copyWith(
        currentPage: page,
        clearSelectedAyah: clearSelection,
      ),
    );
    unawaited(prefsService.setMushafLastPage(page));

    await _ensurePageLoaded(page, isPrimary: true);
    _prefetchAround(page);
  }

  /// Programmatically navigates the [PageView] to [pageNumber] and optionally
  /// focuses `(focusSurah, focusAyah)` once loaded.
  Future<void> goToPage(
    int pageNumber, {
    int? focusSurah,
    int? focusAyah,
  }) async {
    final page = pageNumber.clamp(1, MushafMetadata.totalPages);
    if (focusSurah != null && focusAyah != null) {
      _pendingFocusPage = page;
      _pendingFocusSurah = focusSurah;
      _pendingFocusAyah = focusAyah;
    } else {
      _clearPendingFocus();
    }

    final samePage = page == state.currentPage;
    MushafSelectedAyah? resolvedFocus;
    final loadedPage = state.pages[page];
    if (loadedPage != null && focusSurah != null && focusAyah != null) {
      resolvedFocus = _findFocusInPage(loadedPage, focusSurah, focusAyah);
      if (resolvedFocus != null) {
        _clearPendingFocus();
      }
    }

    emit(
      state.copyWith(
        currentPage: page,
        jumpToken: samePage ? state.jumpToken : state.jumpToken + 1,
        selectedAyah: resolvedFocus,
        clearSelectedAyah: resolvedFocus == null && !samePage,
      ),
    );
    unawaited(prefsService.setMushafLastPage(page));

    await _ensurePageLoaded(page, isPrimary: true);
    _prefetchAround(page);
  }

  Future<void> jumpToSurah(int surahNumber) => goToPage(
        MushafMetadata.startPageForSurah(surahNumber),
        focusSurah: surahNumber,
        focusAyah: 1,
      );

  Future<void> jumpToJuz(int juzNumber) =>
      goToPage(MushafMetadata.startPageForJuz(juzNumber));

  Future<bool> goToBookmark() async {
    final bookmark = state.bookmark ?? prefsService.getBookmark();
    if (bookmark == null) return false;
    emit(state.copyWith(bookmark: bookmark));
    await goToPage(
      bookmark.page,
      focusSurah: bookmark.surah,
      focusAyah: bookmark.ayah,
    );
    return true;
  }

  Future<void> retryPage(int pageNumber) async {
    final page = pageNumber.clamp(1, MushafMetadata.totalPages);
    final nextErrors = Map<int, String>.from(state.pageErrors)..remove(page);
    emit(state.copyWith(pageErrors: nextErrors));
    await _ensurePageLoaded(page, isPrimary: true, forceReload: true);
    _prefetchAround(page);
  }

  void toggleFocusMode() {
    emit(state.copyWith(focusMode: !state.focusMode));
  }

  /// Selects or deselects an ayah and persists `lastRead` with `source: 'mushaf'`.
  Future<void> selectAyah(Ayah ayah, {required int pageNumber}) async {
    final surahNum = ayah.surahNumber ?? 0;
    final current = state.selectedAyah;
    if (current != null &&
        current.surah == surahNum &&
        current.ayah == ayah.numberInSurah &&
        current.page == pageNumber) {
      emit(state.copyWith(clearSelectedAyah: true));
      return;
    }

    final surahName = ayah.surahName ?? 'سورة ${arNum(surahNum)}';
    emit(
      state.copyWith(
        selectedAyah: MushafSelectedAyah(
          surah: surahNum,
          ayah: ayah.numberInSurah,
          page: pageNumber,
          surahName: surahName,
          text: ayah.text,
        ),
      ),
    );

    if (surahNum > 0) {
      await prefsService.setLastRead(
        LastReadPosition(
          surah: surahNum,
          ayah: ayah.numberInSurah,
          page: pageNumber,
          source: 'mushaf',
        ),
      );
      onPrefsChanged?.call();
    }
  }

  void clearSelection() {
    if (state.selectedAyah == null) return;
    emit(state.copyWith(clearSelectedAyah: true));
  }

  /// Saves `ReadingBookmark` in the web-compatible JSON shape (`source: 'mushaf'`).
  Future<String?> saveBookmarkForSelected() async {
    final sel = state.selectedAyah;
    if (sel == null || sel.surah <= 0) return null;

    final bookmark = ReadingBookmark(
      surah: sel.surah,
      ayah: sel.ayah,
      page: sel.page,
      source: 'mushaf',
    );
    await prefsService.setBookmark(bookmark);
    onPrefsChanged?.call();
    emit(state.copyWith(bookmark: bookmark));
    return '${AppStrings.bookmarkSavedPrefix}: ${sel.surahName} · الآية ${arNum(sel.ayah)}';
  }

  String buildCopyAyahText(MushafSelectedAyah sel) =>
      '﴿ ${sel.text} ﴾\n${sel.surahName} · الآية ${arNum(sel.ayah)}';

  String buildShareAyahText(MushafSelectedAyah sel) =>
      '﴿ ${sel.text} ﴾\n— ${sel.surahName} · الآية ${arNum(sel.ayah)}';

  Future<void> _ensurePageLoaded(
    int pageNumber, {
    required bool isPrimary,
    bool forceReload = false,
  }) async {
    final page = pageNumber.clamp(1, MushafMetadata.totalPages);
    if (!forceReload && state.pages.containsKey(page)) {
      _applyPendingFocusIfMatches(state.pages[page]!);
      return;
    }
    if (_inFlightPages.contains(page)) {
      if (isPrimary && !state.loadingPages.contains(page)) {
        emit(
          state.copyWith(
            loadingPages: Set<int>.from(state.loadingPages)..add(page),
          ),
        );
      }
      return;
    }
    _inFlightPages.add(page);

    if (isPrimary) {
      final nextLoading = Set<int>.from(state.loadingPages)..add(page);
      final nextErrors = Map<int, String>.from(state.pageErrors)..remove(page);
      emit(state.copyWith(loadingPages: nextLoading, pageErrors: nextErrors));
    }

    try {
      final res = await quranRepository.getMushafPage(page);
      if (isClosed) return;

      final effectivePrimary = isPrimary || page == state.currentPage;
      final nextLoading = Set<int>.from(state.loadingPages)..remove(page);
      switch (res) {
        case Success<MushafPage>(:final data):
          final nextPages = Map<int, MushafPage>.from(state.pages)
            ..[page] = data;
          final nextErrors = Map<int, String>.from(state.pageErrors)
            ..remove(page);
          MushafSelectedAyah? resolvedFocus;
          if (_pendingFocusPage == page &&
              _pendingFocusSurah != null &&
              _pendingFocusAyah != null) {
            resolvedFocus = _findFocusInPage(
              data,
              _pendingFocusSurah!,
              _pendingFocusAyah!,
            );
            if (resolvedFocus != null) {
              _clearPendingFocus();
            }
          }
          emit(
            state.copyWith(
              pages: nextPages,
              loadingPages: nextLoading,
              pageErrors: nextErrors,
              selectedAyah: resolvedFocus,
            ),
          );
        case Failure<MushafPage>(:final message):
          if (effectivePrimary) {
            final nextErrors = Map<int, String>.from(state.pageErrors)
              ..[page] = message;
            emit(
              state.copyWith(
                loadingPages: nextLoading,
                pageErrors: nextErrors,
              ),
            );
          } else {
            emit(state.copyWith(loadingPages: nextLoading));
          }
      }
    } finally {
      _inFlightPages.remove(page);
    }
  }

  void _prefetchAround(int centerPage) {
    const offsets = [-1, 1, -2, 2];
    for (final delta in offsets) {
      final target = centerPage + delta;
      if (target < 1 || target > MushafMetadata.totalPages) continue;
      if (state.pages.containsKey(target) || _inFlightPages.contains(target)) {
        continue;
      }
      unawaited(_ensurePageLoaded(target, isPrimary: false));
    }
  }

  void _applyPendingFocusIfMatches(MushafPage pageData) {
    if (_pendingFocusPage != pageData.pageNumber ||
        _pendingFocusSurah == null ||
        _pendingFocusAyah == null) {
      return;
    }
    final focus = _findFocusInPage(
      pageData,
      _pendingFocusSurah!,
      _pendingFocusAyah!,
    );
    _clearPendingFocus();
    if (focus != null) {
      emit(state.copyWith(selectedAyah: focus));
    }
  }

  MushafSelectedAyah? _findFocusInPage(
    MushafPage pageData,
    int surahNumber,
    int ayahNumber,
  ) {
    for (final a in pageData.ayahs) {
      if (a.surahNumber == surahNumber && a.numberInSurah == ayahNumber) {
        return MushafSelectedAyah(
          surah: surahNumber,
          ayah: ayahNumber,
          page: pageData.pageNumber,
          surahName: a.surahName ?? 'سورة ${arNum(surahNumber)}',
          text: a.text,
        );
      }
    }
    return null;
  }

  void _clearPendingFocus() {
    _pendingFocusPage = null;
    _pendingFocusSurah = null;
    _pendingFocusAyah = null;
  }
}
