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

  /// Index of the item currently loaded for playback, or null when idle.
  Stream<int?> get currentIndexStream;

  Stream<bool> get playingStream;

  Future<void> dispose();
}
