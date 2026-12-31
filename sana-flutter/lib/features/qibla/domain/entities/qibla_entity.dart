import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/utils/helpers/angle_utils.dart';
import 'package:sana/features/qibla/domain/constants/qibla_tolerances.dart';

class QiblaLocation {
  const QiblaLocation({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QiblaLocation &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

class QiblaEntity {
  const QiblaEntity({
    required this.direction,
    required this.location,
    this.phoneHeading,
    this.tilt = AppConstants.zero,
    this.isLowAccuracy = false,
  });

  /// Qibla bearing in degrees clockwise from true North `[0, 360)`.
  final double direction;

  /// User coordinates used to compute [direction].
  final QiblaLocation location;

  /// Device heading in degrees clockwise from North; null before first reading.
  final double? phoneHeading;

  /// Device tilt from flat in degrees.
  final double tilt;

  /// True when magnetic field strength indicates interference/low accuracy.
  final bool isLowAccuracy;

  double get angleDifference {
    if (phoneHeading == null) return AppConstants.zero;
    return AngleUtils.shortestTurn(direction - phoneHeading!);
  }

  int get remainingDegrees => switch (phoneHeading) {
    final heading? => AngleUtils.angularDistance(direction, heading).round(),
    null => AppConstants.zero.toInt(),
  };

  bool get isNotFlat => tilt > QiblaTolerances.tiltDegrees;

  bool get isFacing =>
      phoneHeading != null &&
      !isNotFlat &&
      !isLowAccuracy &&
      AngleUtils.angularDistance(direction, phoneHeading!) <=
          QiblaTolerances.facingDegrees;

  static const Object _unset = Object();

  QiblaEntity copyWith({
    double? direction,
    QiblaLocation? location,
    Object? phoneHeading = _unset,
    double? tilt,
    bool? isLowAccuracy,
  }) => QiblaEntity(
    direction: direction ?? this.direction,
    location: location ?? this.location,
    phoneHeading: identical(phoneHeading, _unset)
        ? this.phoneHeading
        : (phoneHeading as num?)?.toDouble(),
    tilt: tilt ?? this.tilt,
    isLowAccuracy: isLowAccuracy ?? this.isLowAccuracy,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QiblaEntity &&
          direction == other.direction &&
          location == other.location &&
          phoneHeading == other.phoneHeading &&
          tilt == other.tilt &&
          isLowAccuracy == other.isLowAccuracy;

  @override
  int get hashCode =>
      Object.hash(direction, location, phoneHeading, tilt, isLowAccuracy);
}
