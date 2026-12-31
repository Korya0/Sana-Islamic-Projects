import 'dart:ui' show Color;

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/l10n/generated/app_localizations.dart';
import 'package:sana/core/theme/app_colors.dart';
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

extension QiblaGuidanceKindMessage on QiblaGuidanceKind {
  /// Localized title and subtitle shown for this guidance.
  (String title, String subtitle) message(
    AppLocalizations l10n,
  ) => switch (this) {
    QiblaGuidanceKind.facing => (l10n.qiblaFacing, l10n.qiblaHoldInDirection),
    QiblaGuidanceKind.lowAccuracy => (
      l10n.qiblaLowAccuracy,
      l10n.qiblaFlatSurfaceGuidance,
    ),
    QiblaGuidanceKind.notFlat => (
      l10n.qiblaPlaceFlat,
      l10n.qiblaFlatSurfaceGuidance,
    ),
    QiblaGuidanceKind.waitingForHeading => (
      l10n.qiblaWaitingForHeading,
      l10n.qiblaWaitingForHeadingGuidance,
    ),
    QiblaGuidanceKind.turnRight => (
      l10n.qiblaTurnRight,
      l10n.qiblaTurnGuidance,
    ),
    QiblaGuidanceKind.turnLeft => (l10n.qiblaTurnLeft, l10n.qiblaTurnGuidance),
  };
}

extension QiblaGuidanceToneColor on QiblaGuidanceTone {
  /// Accent color shared by the message card bar and leading icon.
  Color accent(AppColors colors) => switch (this) {
    QiblaGuidanceTone.success => colors.iconBrand,
    QiblaGuidanceTone.error => colors.errorText,
    QiblaGuidanceTone.normal => colors.iconDisabled,
  };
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
    return entity.angleDifference > AppConstants.zero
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

sealed class QiblaFailureState extends QiblaState {
  const QiblaFailureState([this.failure]);

  final Failure? failure;
}

final class QiblaDenied extends QiblaFailureState {
  const QiblaDenied([super.failure]);
}

final class QiblaFailed extends QiblaFailureState {
  const QiblaFailed([super.failure]);
}

final class QiblaUnsupported extends QiblaFailureState {
  const QiblaUnsupported([super.failure]);
}
