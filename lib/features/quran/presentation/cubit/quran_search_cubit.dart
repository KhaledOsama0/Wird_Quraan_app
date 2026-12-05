import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/result.dart';
import '../../domain/models/mushaf_page.dart';
import '../../domain/repositories/quran_repository.dart';

sealed class QuranSearchState extends Equatable {
  const QuranSearchState();

  @override
  List<Object?> get props => [];
}

final class QuranSearchInitial extends QuranSearchState {
  const QuranSearchInitial();
}

final class QuranSearchTooShort extends QuranSearchState {
  const QuranSearchTooShort();
}

final class QuranSearchLoading extends QuranSearchState {
  const QuranSearchLoading(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class QuranSearchLoaded extends QuranSearchState {
  const QuranSearchLoaded({
    required this.query,
    required this.matches,
  });

  final String query;
  final List<QuranSearchMatch> matches;

  @override
  List<Object?> get props => [query, matches];
}

final class QuranSearchError extends QuranSearchState {
  const QuranSearchError({
    required this.query,
    required this.message,
  });

  final String query;
  final String message;

  @override
  List<Object?> get props => [query, message];
}

class QuranSearchCubit extends Cubit<QuranSearchState> {
  QuranSearchCubit({required this.quranRepository})
      : super(const QuranSearchInitial());

  final QuranRepository quranRepository;

  Future<void> search(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.length < 2) {
      emit(const QuranSearchTooShort());
      return;
    }

    emit(QuranSearchLoading(query));
    final res = await quranRepository.searchQuran(query);
    switch (res) {
      case Success<List<QuranSearchMatch>>(:final data):
        emit(
          QuranSearchLoaded(
            query: query,
            matches: data.take(25).toList(growable: false),
          ),
        );
      case Failure<List<QuranSearchMatch>>(:final message):
        emit(QuranSearchError(query: query, message: message));
    }
  }

  void reset() => emit(const QuranSearchInitial());
}

extension QuranSearchErrorMessage on QuranSearchState {
  String get hintOrError => switch (this) {
        QuranSearchInitial() => AppStrings.searchIdleMessage,
        QuranSearchTooShort() => AppStrings.searchMinChars,
        _ => '',
      };
}
