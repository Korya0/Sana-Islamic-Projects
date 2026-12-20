import 'dart:math' as math;

import 'package:sana/core/utils/angle_utils.dart';
import 'package:sana/features/qibla/domain/constants/qibla_tolerances.dart';

abstract final class QiblaCalculator {
  QiblaCalculator._();

  /// Computes the Qibla bearing in degrees clockwise from North `[0, 360)`
  /// from [latitude] and [longitude] toward the Kaaba using spherical
  /// trigonometry.
  static double calculateBearing({
    required double latitude,
    required double longitude,
  }) {
    final userLat = latitude * AngleUtils.degToRad;
    final userLon = longitude * AngleUtils.degToRad;
    final kaabaLat = QiblaTolerances.kaabaLatitude * AngleUtils.degToRad;
    final kaabaLon = QiblaTolerances.kaabaLongitude * AngleUtils.degToRad;

    final deltaLon = kaabaLon - userLon;
    final y = math.sin(deltaLon);
    final x =
        math.cos(userLat) * math.tan(kaabaLat) -
        math.sin(userLat) * math.cos(deltaLon);

    return AngleUtils.normalize(math.atan2(y, x) * AngleUtils.radToDeg);
  }
}
