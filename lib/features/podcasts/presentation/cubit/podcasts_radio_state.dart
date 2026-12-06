import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/data/static_models.dart';
import '../../domain/models/radio_station.dart';

enum RadioDirectoryStatus { loading, loaded, error }

enum RadioStreamStatus { idle, loading, playing, paused, stopped, error }

class PodcastsRadioState extends Equatable {
  const PodcastsRadioState({
    this.podcastsLoading = true,
    this.podcasts = const [],
    this.directoryStatus = RadioDirectoryStatus.loading,
    this.stations = const [],
    this.directoryErrorMessage,
    this.selectedStation,
    this.streamStatus = RadioStreamStatus.idle,
    this.statusText = AppStrings.radioDefaultPrompt,
    this.streamErrorMessage,
  });

  final bool podcastsLoading;
  final List<PodcastItem> podcasts;
  final RadioDirectoryStatus directoryStatus;
  final List<RadioStation> stations;
  final String? directoryErrorMessage;
  final RadioStation? selectedStation;
  final RadioStreamStatus streamStatus;
  final String statusText;
  final String? streamErrorMessage;

  bool get isPlaying => streamStatus == RadioStreamStatus.playing;
  bool get isStreamLoading => streamStatus == RadioStreamStatus.loading;
  bool get hasStreamError => streamStatus == RadioStreamStatus.error;
  bool get canToggle => selectedStation != null && !isStreamLoading;
  bool get showStopButton =>
      selectedStation != null &&
      (streamStatus == RadioStreamStatus.playing ||
          streamStatus == RadioStreamStatus.loading ||
          streamStatus == RadioStreamStatus.error);

  PodcastsRadioState copyWith({
    bool? podcastsLoading,
    List<PodcastItem>? podcasts,
    RadioDirectoryStatus? directoryStatus,
    List<RadioStation>? stations,
    String? directoryErrorMessage,
    bool clearDirectoryError = false,
    RadioStation? selectedStation,
    RadioStreamStatus? streamStatus,
    String? statusText,
    String? streamErrorMessage,
    bool clearStreamError = false,
  }) {
    return PodcastsRadioState(
      podcastsLoading: podcastsLoading ?? this.podcastsLoading,
      podcasts: podcasts ?? this.podcasts,
      directoryStatus: directoryStatus ?? this.directoryStatus,
      stations: stations ?? this.stations,
      directoryErrorMessage: clearDirectoryError
          ? null
          : (directoryErrorMessage ?? this.directoryErrorMessage),
      selectedStation: selectedStation ?? this.selectedStation,
      streamStatus: streamStatus ?? this.streamStatus,
      statusText: statusText ?? this.statusText,
      streamErrorMessage: clearStreamError
          ? null
          : (streamErrorMessage ?? this.streamErrorMessage),
    );
  }

  @override
  List<Object?> get props => [
        podcastsLoading,
        podcasts,
        directoryStatus,
        stations,
        directoryErrorMessage,
        selectedStation,
        streamStatus,
        statusText,
        streamErrorMessage,
      ];
}
