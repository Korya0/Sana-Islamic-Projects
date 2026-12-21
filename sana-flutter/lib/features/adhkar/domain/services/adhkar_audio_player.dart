import 'dart:async';

/// Plays the bundled per-item adhkar recordings (spec Part 6).
///
/// Implementations live in `data/`; the presentation layer only ever sees
/// this contract, so tests substitute a fake.
abstract interface class AdhkarAudioPlayer {
  /// Plays [assetPaths] in order starting at [startIndex], continuing
  /// automatically with the next item when one finishes.
  Future<void> playItems(List<String> assetPaths, {int startIndex = 0});

  Future<void> pause();

  Future<void> resume();

  Future<void> stop();

  Stream<bool> get playingStream;

  /// Index of the item currently playing in the loaded playlist; it moves
  /// with the automatic continuation to the next item's recording.
  Stream<int> get currentIndexStream;

  /// Emits true when the playlist reaches its end, so the caller can reset
  /// its playback session instead of resuming a finished playlist.
  Stream<bool> get completedStream;

  Future<void> dispose();
}
