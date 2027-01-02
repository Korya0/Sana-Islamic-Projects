import 'dart:math' as math;

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/utils/helpers/angle_utils.dart';
import 'package:sana/features/qibla/domain/constants/qibla_geography_constants.dart';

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
    final kaabaLat =
        QiblaGeographyConstants.kaabaLatitude * AngleUtils.degToRad;
    final kaabaLon =
        QiblaGeographyConstants.kaabaLongitude * AngleUtils.degToRad;

    final deltaLon = kaabaLon - userLon;
    final y = math.sin(deltaLon);
    final x =
        math.cos(userLat) * math.tan(kaabaLat) -
        math.sin(userLat) * math.cos(deltaLon);

    return AngleUtils.normalize(math.atan2(y, x) * AngleUtils.radToDeg);
  }

  /// Computes the great-circle distance in kilometers from [latitude] and
  /// [longitude] to the Kaaba using the Haversine formula.
  static double calculateDistanceKm({
    required double latitude,
    required double longitude,
  }) {
    final userLat = latitude * AngleUtils.degToRad;
    final kaabaLat =
        QiblaGeographyConstants.kaabaLatitude * AngleUtils.degToRad;
    final deltaLat =
        (QiblaGeographyConstants.kaabaLatitude - latitude) *
        AngleUtils.degToRad;
    final deltaLon =
        (QiblaGeographyConstants.kaabaLongitude - longitude) *
        AngleUtils.degToRad;

    final sinHalfLat = math.sin(deltaLat * AppConstants.half50);
    final sinHalfLon = math.sin(deltaLon * AppConstants.half50);
    final a =
        sinHalfLat * sinHalfLat +
        math.cos(userLat) * math.cos(kaabaLat) * sinHalfLon * sinHalfLon;
    final c =
        QiblaGeographyConstants.haversineCentralAngleMultiplier *
        math.atan2(
          math.sqrt(a.clamp(AppConstants.zero, AppConstants.one)),
          math.sqrt(
            (AppConstants.one - a).clamp(AppConstants.zero, AppConstants.one),
          ),
        );

    return QiblaGeographyConstants.earthMeanRadiusKm * c;
  }
}
