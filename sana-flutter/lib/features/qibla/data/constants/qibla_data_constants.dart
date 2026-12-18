import 'dart:math' as math;

abstract final class QiblaDataConstants {
  QiblaDataConstants._();

  static const double magStrengthMin15uT = 15.0;
  static const double magStrengthMax95uT = 95.0;
  static const double headingSmoothing025 = 0.25;
  static const double defaultGravityZ = 9.8;
  static const double accNormThreshold = 0.001;
  static const double radToDeg = 180.0 / math.pi;
}
