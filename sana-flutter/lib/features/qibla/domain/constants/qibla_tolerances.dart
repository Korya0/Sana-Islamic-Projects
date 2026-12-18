abstract final class QiblaTolerances {
  QiblaTolerances._();

  /// Heading must be within this many degrees of the Qibla direction.
  static const int facingDegrees = 3;

  /// The phone counts as flat below this tilt angle.
  static const double tiltDegrees = 25.0;

  /// Kaaba coordinates (Masjid al-Haram, Makkah).
  static const double kaabaLatitude = 21.422487;
  static const double kaabaLongitude = 39.826206;
}
