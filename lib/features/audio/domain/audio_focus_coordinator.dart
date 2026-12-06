/// Coordinates playback across audio channels (`quran`, `podcast`, `adhan`)
/// so only one source plays at a time (matching `stopOtherAudio` in `app.js`).
class AudioFocusCoordinator {
  final Map<String, Future<void> Function()> _stopCallbacks = {};
  String? _activeChannel;

  String? get activeChannel => _activeChannel;

  void registerChannel(
    String channel,
    Future<void> Function() stopCallback,
  ) {
    _stopCallbacks[channel] = stopCallback;
  }

  void unregisterChannel(String channel) {
    _stopCallbacks.remove(channel);
    if (_activeChannel == channel) {
      _activeChannel = null;
    }
  }

  /// Stops every other registered audio channel before [requester] plays.
  Future<void> claimFocus(String requester) async {
    _activeChannel = requester;
    for (final entry in _stopCallbacks.entries.toList(growable: false)) {
      if (entry.key == requester) continue;
      await entry.value();
    }
  }
}
