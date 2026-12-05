import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/storage/prefs_models.dart';
import '../../../../core/storage/prefs_service.dart';

class SavedAyahsState extends Equatable {
  const SavedAyahsState(this.ayahs);

  final List<SavedAyah> ayahs;

  bool containsKey(String key) => ayahs.any((item) => item.key == key);

  @override
  List<Object?> get props => [ayahs];
}

class SavedAyahsCubit extends Cubit<SavedAyahsState> {
  SavedAyahsCubit({required this.prefsService})
      : super(SavedAyahsState(prefsService.getSavedAyahs()));

  final PrefsService prefsService;

  void reload() {
    emit(SavedAyahsState(prefsService.getSavedAyahs()));
  }

  /// Toggles a saved ayah, unshifting newly saved items to the top (matching `app.js`).
  Future<bool> toggle(SavedAyah item) async {
    final current = List<SavedAyah>.from(state.ayahs);
    final idx = current.indexWhere((x) => x.key == item.key);
    final bool saved;
    if (idx != -1) {
      current.removeAt(idx);
      saved = false;
    } else {
      current.insert(0, item);
      saved = true;
    }
    await prefsService.setSavedAyahs(current);
    emit(SavedAyahsState(List<SavedAyah>.unmodifiable(current)));
    return saved;
  }

  Future<void> remove(String key) async {
    final next = state.ayahs
        .where((x) => x.key != key)
        .toList(growable: false);
    await prefsService.setSavedAyahs(next);
    emit(SavedAyahsState(next));
  }
}
