import 'dart:async';

import 'package:sana/features/adhkar/domain/services/adhkar_audio_player.dart';

/// In-memory [AdhkarAudioPlayer] for cubit and widget tests: records calls
/// and lets tests drive the playing stream.
final class FakeAdhkarAudioPlayer implements AdhkarAudioPlayer {
  final StreamController<bool> _playingController =
      StreamController<bool>.broadcast();
  final StreamController<bool> _completedController =
      StreamController<bool>.broadcast();

  int stopCalls = 0;
  int pauseCalls = 0;
  int resumeCalls = 0;
  final List<({List<String> paths, int startIndex})> playCalls = [];

  void emitPlaying(bool playing) => _playingController.add(playing);

  void emitCompleted(bool completed) => _completedController.add(completed);

  @override
  Future<void> playItems(List<String> assetPaths, {int startIndex = 0}) async {
    playCalls.add((paths: assetPaths, startIndex: startIndex));
  }

  @override
  Future<void> pause() async => pauseCalls++;

  @override
  Future<void> resume() async => resumeCalls++;

  @override
  Future<void> stop() async => stopCalls++;

  @override
  Stream<bool> get playingStream => _playingController.stream;

  @override
  Stream<bool> get completedStream => _completedController.stream;

  @override
  Future<void> dispose() async {
    await _playingController.close();
    await _completedController.close();
  }
}
