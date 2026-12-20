import 'dart:async';

import 'package:sana/features/adhkar/domain/services/volume_direction.dart';

/// Hardware volume-button counting bridge (spec Part 5).
///
/// The native side only intercepts the keys while [setEnabled] was called
/// with `true` from Dart, so the enable/disable lifetime stays in Dart:
/// a counter screen enables it while visible and disables it on exit.
abstract interface class VolumeButtonsService {
  /// Volume presses forwarded from the platform while enabled.
  Stream<VolumeDirection> get events;

  /// Never throws: platforms without the native bridge (or with the
  /// activity not ready yet) treat the call as a no-op.
  Future<void> setEnabled(bool enabled);

  Future<void> dispose();
}
