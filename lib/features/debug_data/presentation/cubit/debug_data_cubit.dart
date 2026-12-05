import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/static_data_loader.dart';
import '../../../../core/storage/cache_store.dart';
import '../../../../core/utils/result.dart';
import '../../../quran/domain/models/ayah.dart';
import '../../../quran/domain/models/ayah_timing.dart';
import '../../../quran/domain/models/mushaf_page.dart';
import '../../../quran/domain/models/surah.dart';
import '../../../quran/domain/repositories/quran_repository.dart';
import '../../../quran/domain/repositories/tafsir_repository.dart';
import '../../../quran/domain/repositories/timings_repository.dart';

class DebugFetchSummary extends Equatable {
  const DebugFetchSummary({
    required this.surahCount,
    required this.surahsFromCache,
    required this.surahName,
    required this.surahAyahCount,
    required this.surahFromCache,
    required this.mushafPageNumber,
    required this.mushafAyahCount,
    required this.mushafFromCache,
    required this.tafsirText,
    required this.tafsirFromCache,
    required this.timingRowsCount,
    required this.timingFromCache,
    required this.dailyVersesCount,
    required this.adhkarCategoriesCount,
    required this.adhkarItemsCount,
    required this.duasCount,
    required this.seerahEventsCount,
    required this.podcastsCount,
    required this.permanentCacheCount,
    required this.ttlCacheCount,
    this.errors = const [],
  });

  final int surahCount;
  final bool surahsFromCache;
  final String surahName;
  final int surahAyahCount;
  final bool surahFromCache;
  final int mushafPageNumber;
  final int mushafAyahCount;
  final bool mushafFromCache;
  final String tafsirText;
  final bool tafsirFromCache;
  final int timingRowsCount;
  final bool timingFromCache;
  final int dailyVersesCount;
  final int adhkarCategoriesCount;
  final int adhkarItemsCount;
  final int duasCount;
  final int seerahEventsCount;
  final int podcastsCount;
  final int permanentCacheCount;
  final int ttlCacheCount;
  final List<String> errors;

  @override
  List<Object?> get props => [
        surahCount,
        surahsFromCache,
        surahName,
        surahAyahCount,
        surahFromCache,
        mushafPageNumber,
        mushafAyahCount,
        mushafFromCache,
        tafsirText,
        tafsirFromCache,
        timingRowsCount,
        timingFromCache,
        dailyVersesCount,
        adhkarCategoriesCount,
        adhkarItemsCount,
        duasCount,
        seerahEventsCount,
        podcastsCount,
        permanentCacheCount,
        ttlCacheCount,
        errors,
      ];
}

sealed class DebugDataState extends Equatable {
  const DebugDataState();

  @override
  List<Object?> get props => [];
}

final class DebugDataInitial extends DebugDataState {
  const DebugDataInitial();
}

final class DebugDataLoading extends DebugDataState {
  const DebugDataLoading();
}

final class DebugDataLoaded extends DebugDataState {
  const DebugDataLoaded(this.summary);

  final DebugFetchSummary summary;

  @override
  List<Object?> get props => [summary];
}

final class DebugDataError extends DebugDataState {
  const DebugDataError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Temporary Task 2 debug cubit verifying repositories, Hive cache, and static JSON loaders.
// TODO(task-10): Remove temporary Task 2 debug cubit.
class DebugDataCubit extends Cubit<DebugDataState> {
  DebugDataCubit({
    required QuranRepository quranRepository,
    required TafsirRepository tafsirRepository,
    required TimingsRepository timingsRepository,
    required StaticDataLoader staticDataLoader,
    required CacheStore cacheStore,
  }) : super(const DebugDataInitial()) {
    _quranRepository = quranRepository;
    _tafsirRepository = tafsirRepository;
    _timingsRepository = timingsRepository;
    _staticDataLoader = staticDataLoader;
    _cacheStore = cacheStore;
  }

  late final QuranRepository _quranRepository;
  late final TafsirRepository _tafsirRepository;
  late final TimingsRepository _timingsRepository;
  late final StaticDataLoader _staticDataLoader;
  late final CacheStore _cacheStore;

  Future<void> runChecks() async {
    emit(const DebugDataLoading());
    try {
      final errors = <String>[];

      final surahsRes = await _quranRepository.getSurahList();
      final surahRes = await _quranRepository.getSurah(1);
      final pageRes = await _quranRepository.getMushafPage(1);
      final tafsirRes = await _tafsirRepository.getAyahTafsir(1, 1);
      final timingRes = await _timingsRepository.getSurahTimings('afs', 1);

      final dailyVerses = await _staticDataLoader.loadDailyVerses();
      final adhkar = await _staticDataLoader.loadAdhkar();
      final duas = await _staticDataLoader.loadDuas();
      final seerah = await _staticDataLoader.loadSeerah();
      final podcasts = await _staticDataLoader.loadPodcasts();

      int surahCount = 0;
      bool surahsFromCache = false;
      switch (surahsRes) {
        case Success<List<Surah>>(:final data, :final fromCache):
          surahCount = data.length;
          surahsFromCache = fromCache;
        case Failure<List<Surah>>(:final message):
          errors.add('فهرس السور: $message');
      }

      String surahName = '—';
      int surahAyahCount = 0;
      bool surahFromCache = false;
      switch (surahRes) {
        case Success<SurahDetail>(:final data, :final fromCache):
          surahName = data.surah.name;
          surahAyahCount = data.ayahs.length;
          surahFromCache = fromCache;
        case Failure<SurahDetail>(:final message):
          errors.add('السورة: $message');
      }

      int mushafPageNumber = 0;
      int mushafAyahCount = 0;
      bool mushafFromCache = false;
      switch (pageRes) {
        case Success<MushafPage>(:final data, :final fromCache):
          mushafPageNumber = data.pageNumber;
          mushafAyahCount = data.ayahs.length;
          mushafFromCache = fromCache;
        case Failure<MushafPage>(:final message):
          errors.add('صفحة المصحف: $message');
      }

      String tafsirText = '—';
      bool tafsirFromCache = false;
      switch (tafsirRes) {
        case Success<TafsirEntry>(:final data, :final fromCache):
          tafsirText = data.text;
          tafsirFromCache = fromCache;
        case Failure<TafsirEntry>(:final message):
          errors.add('التفسير: $message');
      }

      int timingRowsCount = 0;
      bool timingFromCache = false;
      switch (timingRes) {
        case Success<SurahTimings?>(:final data, :final fromCache):
          timingRowsCount = data?.rows.length ?? 0;
          timingFromCache = fromCache;
        case Failure<SurahTimings?>(:final message):
          errors.add('التوقيتات: $message');
      }

      final adhkarItemsCount =
          adhkar.values.fold<int>(0, (acc, items) => acc + items.length);

      emit(
        DebugDataLoaded(
          DebugFetchSummary(
            surahCount: surahCount,
            surahsFromCache: surahsFromCache,
            surahName: surahName,
            surahAyahCount: surahAyahCount,
            surahFromCache: surahFromCache,
            mushafPageNumber: mushafPageNumber,
            mushafAyahCount: mushafAyahCount,
            mushafFromCache: mushafFromCache,
            tafsirText: tafsirText,
            tafsirFromCache: tafsirFromCache,
            timingRowsCount: timingRowsCount,
            timingFromCache: timingFromCache,
            dailyVersesCount: dailyVerses.length,
            adhkarCategoriesCount: adhkar.length,
            adhkarItemsCount: adhkarItemsCount,
            duasCount: duas.items.length,
            seerahEventsCount: seerah.events.length,
            podcastsCount: podcasts.length,
            permanentCacheCount: await _cacheStore.permanentEntryCount(),
            ttlCacheCount: await _cacheStore.ttlEntryCount(),
            errors: errors,
          ),
        ),
      );
    } catch (e) {
      emit(DebugDataError(e.toString()));
    }
  }

  Future<void> clearCache() async {
    await _cacheStore.clearAll();
    emit(const DebugDataInitial());
  }
}
