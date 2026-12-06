import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/static_data_loader.dart';
import '../../../../core/data/static_models.dart';
import 'seerah_state.dart';

/// State manager for the Seerah timeline, era filter, and event navigation.
class SeerahCubit extends Cubit<SeerahState> {
  SeerahCubit({required StaticDataLoader staticDataLoader})
      : _loader = staticDataLoader,
        super(const SeerahState());

  final StaticDataLoader _loader;
  bool _loaded = false;

  Future<void> ensureLoaded() async {
    if (_loaded && state.events.isNotEmpty) return;
    await init();
  }

  Future<void> init() async {
    _loaded = true;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final catalog = await _loader.loadSeerah();
      if (isClosed) return;
      _loaded = true;
      final firstId = catalog.events.isNotEmpty ? catalog.events.first.id : null;
      emit(
        state.copyWith(
          isLoading: false,
          eraLabels: catalog.eras,
          events: catalog.events,
          selectedEventId: state.selectedEventId ?? firstId,
          clearError: true,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void selectEra(String era) {
    final normalized = era.isEmpty ? 'all' : era;
    final nextState = state.copyWith(activeEra: normalized);
    final ordered = nextState.orderedFilteredEvents;
    final keepSelected = ordered.any((e) => e.id == state.selectedEventId);
    emit(
      nextState.copyWith(
        selectedEventId: keepSelected
            ? state.selectedEventId
            : (ordered.isNotEmpty ? ordered.first.id : null),
        clearSelectedEvent: ordered.isEmpty,
      ),
    );
  }

  void selectEvent(String eventId) {
    emit(state.copyWith(selectedEventId: eventId));
  }

  void selectPrevious() {
    final nav = navigationList();
    final current = state.selectedEvent;
    if (nav.isEmpty || current == null) return;
    final idx = nav.indexWhere((e) => e.id == current.id);
    if (idx > 0) {
      emit(state.copyWith(selectedEventId: nav[idx - 1].id));
    }
  }

  void selectNext() {
    final nav = navigationList();
    final current = state.selectedEvent;
    if (nav.isEmpty || current == null) return;
    final idx = nav.indexWhere((e) => e.id == current.id);
    if (idx != -1 && idx + 1 < nav.length) {
      emit(state.copyWith(selectedEventId: nav[idx + 1].id));
    }
  }

  /// Active ordered list used when navigating between events.
  List<SeerahEvent> navigationList() {
    final filtered = state.orderedFilteredEvents;
    if (filtered.isNotEmpty) return filtered;
    return state.events;
  }
}
