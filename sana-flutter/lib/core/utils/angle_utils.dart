abstract final class AngleUtils {
  AngleUtils._();

  static const double fullCircle = 360.0;
  static const double halfCircle = 180.0;

  /// Normalizes any angle in degrees to `[0, 360)`.
  static double normalize(double angle) =>
      ((angle % fullCircle) + fullCircle) % fullCircle;

  /// Returns the shortest signed turn in `[-180, 180)` from 0.
  static double shortestTurn(double delta) =>
      ((delta + fullCircle + halfCircle) % fullCircle) - halfCircle;
}
