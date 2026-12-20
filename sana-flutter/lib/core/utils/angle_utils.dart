import 'dart:math' as math;

abstract final class AngleUtils {
  AngleUtils._();

  static const double fullCircle = 360.0;
  static const double halfCircle = 180.0;
  static const double degToRad = math.pi / halfCircle;
  static const double radToDeg = halfCircle / math.pi;

  /// Normalizes any angle in degrees to `[0, 360)`.
  static double normalize(double angle) =>
      ((angle % fullCircle) + fullCircle) % fullCircle;

  /// Returns the shortest signed turn in `[-180, 180)` from 0.
  static double shortestTurn(double delta) =>
      ((delta + fullCircle + halfCircle) % fullCircle) - halfCircle;

  /// Returns the absolute shortest distance in degrees between [a] and [b].
  static double angularDistance(double a, double b) =>
      shortestTurn(a - b).abs();
}
