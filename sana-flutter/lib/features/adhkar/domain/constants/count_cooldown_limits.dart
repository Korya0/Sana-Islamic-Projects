/// Timing limits for the anti-spam gap between accepted counts.
abstract final class CountCooldownLimits {
  /// Minimum gap between accepted counts, always on (even with the adaptive
  /// setting off): stops double-fire bursts without feeling laggy.
  static const int minMs = 250;

  /// Added per Arabic letter of the counted dhikr when the adaptive cooldown
  /// is on: a longer text needs longer to be read.
  static const int perLetterMs = 25;

  /// Cap so a long dhikr never blocks the counter for too long.
  static const int maxMs = 2000;
}
