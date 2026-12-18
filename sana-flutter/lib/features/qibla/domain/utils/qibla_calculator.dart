import 'dart:math' as math;

import 'package:sana/core/utils/angle_utils.dart';
import 'package:sana/features/qibla/domain/constants/qibla_tolerances.dart';

abstract final class QiblaCalculator {
  QiblaCalculator._();

  static const double _degToRad = math.pi / 180.0;
  static const double _radToDeg = 180.0 / math.pi;

  /// Computes the Qibla bearing in degrees clockwise from North `[0, 360)`
  /// from [latitude] and [longitude] toward the Kaaba using spherical
  /// trigonometry.
  static double calculateBearing({
    required double latitude,
    required double longitude,
  }) {
    final userLat = latitude * _degToRad;
    final userLon = longitude * _degToRad;
    final kaabaLat = QiblaTolerances.kaabaLatitude * _degToRad;
    final kaabaLon = QiblaTolerances.kaabaLongitude * _degToRad;

    final deltaLon = kaabaLon - userLon;
    final y = math.sin(deltaLon);
    final x =
        math.cos(userLat) * math.tan(kaabaLat) -
        math.sin(userLat) * math.cos(deltaLon);

    return AngleUtils.normalize(math.atan2(y, x) * _radToDeg);
  }
}
