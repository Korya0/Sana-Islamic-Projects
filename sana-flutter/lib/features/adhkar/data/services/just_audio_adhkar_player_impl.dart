import 'dart:async';

import 'package:just_audio/just_audio.dart';

import 'package:sana/features/adhkar/domain/services/adhkar_audio_player.dart';

/// [AdhkarAudioPlayer] backed by `just_audio` (approved 2026-12-16).
///
/// The whole category is loaded as one playlist, so playback continues
/// automatically with the next item's recording when one finishes
/// (spec Part 6); callers stop it on manual navigation or exit.
final class JustAudioAdhkarPlayerImpl implements AdhkarAudioPlayer {
  JustAudioAdhkarPlayerImpl([AudioPlayer? player])
    : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  @override
  Future<void> playItems(List<String> assetPaths, {int startIndex = 0}) async {
    if (assetPaths.isEmpty) return;
    await _player.setAudioSources(
      assetPaths.map(AudioSource.asset).toList(),
      initialIndex: startIndex,
    );
    // play() only completes when the whole playlist ends; start it and
    // let the streams report progress instead of awaiting completion.
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() async => unawaited(_player.play());

  @override
  Future<void> stop() => _player.stop();

  @override
  Stream<bool> get playingStream => _player.playingStream;

  @override
  Stream<int> get currentIndexStream =>
      _player.currentIndexStream.where((index) => index != null).cast<int>();

  @override
  Stream<bool> get completedStream => _player.processingStateStream
      .map((state) => state == ProcessingState.completed)
      .distinct();

  @override
  Future<void> dispose() => _player.dispose();
}
