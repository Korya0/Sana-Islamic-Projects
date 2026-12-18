import 'dart:async';

import 'package:sana/features/adhkar/domain/services/volume_buttons_service.dart';
import 'package:sana/features/adhkar/domain/services/volume_direction.dart';

/// In-memory fake of the volume-buttons bridge for cubit tests.
final class FakeVolumeButtonsService implements VolumeButtonsService {
  final StreamController<VolumeDirection> controller =
      StreamController<VolumeDirection>.broadcast();
  final List<bool> setEnabledCalls = [];

  bool? get lastEnabled =>
      setEnabledCalls.isEmpty ? null : setEnabledCalls.last;

  @override
  Stream<VolumeDirection> get events => controller.stream;

  @override
  Future<void> setEnabled(bool enabled) async => setEnabledCalls.add(enabled);

  @override
  Future<void> dispose() => controller.close();
}
