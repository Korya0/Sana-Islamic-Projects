abstract final class QiblaDataConstants {
  QiblaDataConstants._();

  static const double minimumMagneticFieldStrengthMicroteslas = 15.0;
  static const double maximumMagneticFieldStrengthMicroteslas = 95.0;
  static const double headingSmoothingFactor = 0.25;
  static const double gyroscopeFusionFactor = 0.92;
  static const double maximumGyroscopeDeltaSeconds = 0.5;
  static const double standardGravityMetersPerSecondSquared = 9.8;
  static const double minimumAccelerationNorm = 0.001;
}
