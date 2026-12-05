import 'package:equatable/equatable.dart';

import '../../../../core/storage/prefs_models.dart';
import '../../../quran/domain/models/mushaf_page.dart';

class MushafSelectedAyah extends Equatable {
  const MushafSelectedAyah({
    required this.surah,
    required this.ayah,
    required this.page,
    required this.surahName,
    required this.text,
  });

  final int surah;
  final int ayah;
  final int page;
  final String surahName;
  final String text;

  @override
  List<Object?> get props => [surah, ayah, page, surahName, text];
}

class MushafState extends Equatable {
  const MushafState({
    required this.currentPage,
    this.pages = const {},
    this.loadingPages = const {},
    this.pageErrors = const {},
    this.selectedAyah,
    this.bookmark,
    this.focusMode = false,
    this.jumpToken = 0,
  });

  final int currentPage;
  final Map<int, MushafPage> pages;
  final Set<int> loadingPages;
  final Map<int, String> pageErrors;
  final MushafSelectedAyah? selectedAyah;
  final ReadingBookmark? bookmark;
  final bool focusMode;
  final int jumpToken;

  MushafPage? pageData(int pageNumber) => pages[pageNumber];
  bool isLoadingPage(int pageNumber) => loadingPages.contains(pageNumber);
  String? errorForPage(int pageNumber) => pageErrors[pageNumber];

  MushafState copyWith({
    int? currentPage,
    Map<int, MushafPage>? pages,
    Set<int>? loadingPages,
    Map<int, String>? pageErrors,
    MushafSelectedAyah? selectedAyah,
    bool clearSelectedAyah = false,
    ReadingBookmark? bookmark,
    bool clearBookmark = false,
    bool? focusMode,
    int? jumpToken,
  }) {
    return MushafState(
      currentPage: currentPage ?? this.currentPage,
      pages: pages ?? this.pages,
      loadingPages: loadingPages ?? this.loadingPages,
      pageErrors: pageErrors ?? this.pageErrors,
      selectedAyah:
          clearSelectedAyah ? null : (selectedAyah ?? this.selectedAyah),
      bookmark: clearBookmark ? null : (bookmark ?? this.bookmark),
      focusMode: focusMode ?? this.focusMode,
      jumpToken: jumpToken ?? this.jumpToken,
    );
  }

  @override
  List<Object?> get props => [
        currentPage,
        pages,
        loadingPages,
        pageErrors,
        selectedAyah,
        bookmark,
        focusMode,
        jumpToken,
      ];
}
