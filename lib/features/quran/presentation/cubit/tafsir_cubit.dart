import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/result.dart';
import '../../domain/models/mushaf_page.dart';
import '../../domain/repositories/tafsir_repository.dart';

sealed class TafsirState extends Equatable {
  const TafsirState();

  @override
  List<Object?> get props => [];
}

final class TafsirLoading extends TafsirState {
  const TafsirLoading();
}

final class TafsirLoaded extends TafsirState {
  const TafsirLoaded(this.entry);

  final TafsirEntry entry;

  @override
  List<Object?> get props => [entry];
}

final class TafsirError extends TafsirState {
  const TafsirError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class TafsirCubit extends Cubit<TafsirState> {
  TafsirCubit({required this.tafsirRepository})
      : super(const TafsirLoading());

  final TafsirRepository tafsirRepository;

  Future<void> load(int surahNumber, int ayahNumber) async {
    emit(const TafsirLoading());
    final res = await tafsirRepository.getAyahTafsir(surahNumber, ayahNumber);
    switch (res) {
      case Success<TafsirEntry>(:final data):
        emit(TafsirLoaded(data));
      case Failure<TafsirEntry>(:final message):
        emit(TafsirError(message));
    }
  }
}
