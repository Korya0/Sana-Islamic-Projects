abstract final class QiblaDataConstants {
  QiblaDataConstants._();

  static const double magStrengthMin15uT = 15.0;
  static const double magStrengthMax95uT = 95.0;
  static const double headingSmoothing025 = 0.25;
  static const double gyroFusionAlpha = 0.92;
  static const double maxGyroDeltaSeconds = 0.5;
  static const double defaultGravityZ = 9.8;
  static const double accNormThreshold = 0.001;
}
