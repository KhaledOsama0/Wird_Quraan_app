import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/data/static_models.dart';

class SeerahEraGroup extends Equatable {
  const SeerahEraGroup({
    required this.eraKey,
    required this.eraLabel,
    required this.events,
  });

  final String eraKey;
  final String eraLabel;
  final List<SeerahEvent> events;

  @override
  List<Object?> get props => [eraKey, eraLabel, events];
}

class SeerahState extends Equatable {
  const SeerahState({
    this.isLoading = true,
    this.eraLabels = const {
      'makkah': AppStrings.seerahEraMakkah,
      'madinah': AppStrings.seerahEraMadinah,
      'conquests': AppStrings.seerahEraConquests,
    },
    this.events = const [],
    this.activeEra = 'all',
    this.selectedEventId,
    this.errorMessage,
  });

  final bool isLoading;
  final Map<String, String> eraLabels;
  final List<SeerahEvent> events;
  final String activeEra;
  final String? selectedEventId;
  final String? errorMessage;

  List<SeerahEvent> get filteredEvents {
    if (activeEra == 'all') return events;
    return events.where((e) => e.era == activeEra).toList(growable: false);
  }

  /// Groups filtered events by era in era-catalog order.
  List<SeerahEraGroup> get groupedEvents {
    final visible = filteredEvents;
    if (visible.isEmpty) return const [];

    final orderedKeys = <String>[
      ...eraLabels.keys,
      for (final ev in visible)
        if (!eraLabels.containsKey(ev.era)) ev.era,
    ];

    final groups = <SeerahEraGroup>[];
    for (final key in orderedKeys) {
      if (activeEra != 'all' && key != activeEra) continue;
      final eraEvents =
          visible.where((ev) => ev.era == key).toList(growable: false);
      if (eraEvents.isEmpty) continue;
      groups.add(
        SeerahEraGroup(
          eraKey: key,
          eraLabel: labelForEra(key),
          events: eraEvents,
        ),
      );
    }
    return groups;
  }

  /// Events displayed in logical navigation order (matching grouped eras).
  List<SeerahEvent> get orderedFilteredEvents => [
        for (final group in groupedEvents) ...group.events,
      ];

  SeerahEvent? get selectedEvent {
    final ordered = orderedFilteredEvents;
    if (ordered.isEmpty) return null;
    if (selectedEventId != null) {
      for (final ev in ordered) {
        if (ev.id == selectedEventId) return ev;
      }
    }
    return ordered.first;
  }

  SeerahEvent? eventById(String? eventId) {
    if (eventId == null) return null;
    for (final ev in events) {
      if (ev.id == eventId) return ev;
    }
    return null;
  }

  String labelForEra(String era) {
    return eraLabels[era] ??
        switch (era) {
          'makkah' => AppStrings.seerahEraMakkah,
          'madinah' => AppStrings.seerahEraMadinah,
          'conquests' => AppStrings.seerahEraConquests,
          _ => AppStrings.destSeerah,
        };
  }

  SeerahState copyWith({
    bool? isLoading,
    Map<String, String>? eraLabels,
    List<SeerahEvent>? events,
    String? activeEra,
    String? selectedEventId,
    bool clearSelectedEvent = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SeerahState(
      isLoading: isLoading ?? this.isLoading,
      eraLabels: eraLabels ?? this.eraLabels,
      events: events ?? this.events,
      activeEra: activeEra ?? this.activeEra,
      selectedEventId:
          clearSelectedEvent ? null : (selectedEventId ?? this.selectedEventId),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        eraLabels,
        events,
        activeEra,
        selectedEventId,
        errorMessage,
      ];
}
