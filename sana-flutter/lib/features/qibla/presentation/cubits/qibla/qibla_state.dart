import 'package:sana/core/error/failure.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';

enum QiblaGuidanceTone { normal, success, error }

enum QiblaGuidanceKind {
  facing,
  lowAccuracy,
  notFlat,
  waitingForHeading,
  turnRight,
  turnLeft,
}

sealed class QiblaState {
  const QiblaState();
}

final class QiblaInitial extends QiblaState {
  const QiblaInitial();
}

final class QiblaPermission extends QiblaState {
  const QiblaPermission();
}

final class QiblaLoading extends QiblaState {
  const QiblaLoading();
}

final class QiblaCompass extends QiblaState {
  const QiblaCompass({required this.entity});

  final QiblaEntity entity;

  QiblaGuidanceKind get guidanceKind {
    if (entity.isFacing) return QiblaGuidanceKind.facing;
    if (entity.isLowAccuracy) return QiblaGuidanceKind.lowAccuracy;
    if (entity.isNotFlat) return QiblaGuidanceKind.notFlat;
    if (entity.phoneHeading == null) return QiblaGuidanceKind.waitingForHeading;
    return entity.angleDifference > 0
        ? QiblaGuidanceKind.turnRight
        : QiblaGuidanceKind.turnLeft;
  }

  QiblaGuidanceTone get guidanceTone {
    if (entity.isFacing) return QiblaGuidanceTone.success;
    if (entity.isLowAccuracy || entity.isNotFlat) {
      return QiblaGuidanceTone.error;
    }
    return QiblaGuidanceTone.normal;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is QiblaCompass && entity == other.entity;

  @override
  int get hashCode => entity.hashCode;
}

final class QiblaDenied extends QiblaState {
  const QiblaDenied([this.failure]);

  final Failure? failure;
}

final class QiblaFailed extends QiblaState {
  const QiblaFailed([this.failure]);

  final Failure? failure;
}

final class QiblaUnsupported extends QiblaState {
  const QiblaUnsupported([this.failure]);

  final Failure? failure;
}
