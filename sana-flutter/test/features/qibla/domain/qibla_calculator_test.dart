import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/utils/helpers/angle_utils.dart';
import 'package:sana/features/qibla/domain/constants/qibla_geography_constants.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/utils/qibla_calculator.dart';

void main() {
  group('AngleUtils', () {
    test('normalize wraps negative and >=360 angles into [0, 360)', () {
      expect(AngleUtils.normalize(-90), 270.0);
      expect(AngleUtils.normalize(450), 90.0);
      expect(AngleUtils.normalize(360), 0.0);
    });

    test('shortestTurn returns signed turn in [-180, 180)', () {
      expect(AngleUtils.shortestTurn(350), -10.0);
      expect(AngleUtils.shortestTurn(-350), 10.0);
      expect(AngleUtils.shortestTurn(10), 10.0);
    });
  });

  group('QiblaCalculator', () {
    test('Cairo bearing is roughly southeast (~136 deg)', () {
      final bearing = QiblaCalculator.calculateBearing(
        latitude: 30.0444,
        longitude: 31.2357,
      );
      expect(bearing, inInclusiveRange(134.0, 138.0));
    });

    test('Cairo is about 1,287 km from the Kaaba', () {
      final distance = QiblaCalculator.calculateDistanceKm(
        latitude: 30.0444,
        longitude: 31.2357,
      );
      expect(distance, inInclusiveRange(1285.0, 1290.0));
    });

    test('distance from the Kaaba to itself is zero', () {
      final distance = QiblaCalculator.calculateDistanceKm(
        latitude: QiblaGeographyConstants.kaabaLatitude,
        longitude: QiblaGeographyConstants.kaabaLongitude,
      );
      expect(distance, 0.0);
    });

    test('distance from the antipode of the Kaaba is finite', () {
      final distance = QiblaCalculator.calculateDistanceKm(
        latitude: -QiblaGeographyConstants.kaabaLatitude,
        longitude: QiblaGeographyConstants.kaabaLongitude - 180.0,
      );
      expect(distance.isFinite, isTrue);
      expect(distance, closeTo(20015.0, 5.0));
    });

    test('New York bearing is roughly northeast (~58 deg)', () {
      final bearing = QiblaCalculator.calculateBearing(
        latitude: 40.7128,
        longitude: -74.0060,
      );
      expect(bearing, inInclusiveRange(57.0, 60.0));
    });
  });

  group('QiblaEntity', () {
    const location = QiblaLocation(latitude: 30.0444, longitude: 31.2357);

    test('isFacing is true only when flat, accurate, and within tolerance', () {
      const facing = QiblaEntity(
        direction: 136,
        location: location,
        phoneHeading: 134,
        tilt: 10,
      );
      expect(facing.isFacing, isTrue);

      final tilted = facing.copyWith(tilt: 30);
      expect(tilted.isNotFlat, isTrue);
      expect(tilted.isFacing, isFalse);

      final lowAcc = facing.copyWith(isLowAccuracy: true);
      expect(lowAcc.isFacing, isFalse);

      final offAngle = facing.copyWith(phoneHeading: 150);
      expect(offAngle.isFacing, isFalse);
      expect(offAngle.remainingDegrees, 14);

      final clearedHeading = facing.copyWith(phoneHeading: null);
      expect(clearedHeading.phoneHeading, isNull);
      expect(clearedHeading.isFacing, isFalse);
      expect(clearedHeading.remainingDegrees, 0);
      expect(clearedHeading.angleDifference, 0.0);
    });
  });
}
