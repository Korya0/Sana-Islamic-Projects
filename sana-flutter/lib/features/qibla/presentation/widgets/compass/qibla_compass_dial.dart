import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/helpers/angle_utils.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/animations/app_animated_value.dart';
import 'package:sana/features/qibla/presentation/constants/qibla_ui_constants.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/compass_dial_painter.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/compass_kaaba_icon.dart';

class QiblaCompassDial extends StatefulWidget {
  const QiblaCompassDial({
    required this.direction,
    required this.phoneHeading,
    required this.isFacing,
    this.guidanceKind,
    super.key,
  });

  final double direction;
  final double? phoneHeading;
  final bool isFacing;
  final QiblaGuidanceKind? guidanceKind;

  @override
  State<QiblaCompassDial> createState() => _QiblaCompassDialState();
}

class _QiblaCompassDialState extends State<QiblaCompassDial> {
  double _animatedHeading = AppConstants.zero;
  double _previousAbsOffset = AngleUtils.halfCircle;
  bool _isApproaching = true;

  @override
  void initState() {
    super.initState();
    _animatedHeading = widget.phoneHeading ?? AppConstants.zero;
    _previousAbsOffset = _computeAbsOffset(widget.direction, _animatedHeading);
  }

  @override
  void didUpdateWidget(QiblaCompassDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = widget.phoneHeading ?? AppConstants.zero;
    final delta = AngleUtils.shortestTurn(target - _animatedHeading);
    _animatedHeading += delta;

    final absOffset = _computeAbsOffset(widget.direction, target);
    if (widget.isFacing) {
      _isApproaching = true;
      _previousAbsOffset = absOffset;
    } else if (absOffset <
        _previousAbsOffset - QiblaUiConstants.directionDeadbandDegrees) {
      _isApproaching = true;
      _previousAbsOffset = absOffset;
    } else if (absOffset >
        _previousAbsOffset + QiblaUiConstants.directionDeadbandDegrees) {
      _isApproaching = false;
      _previousAbsOffset = absOffset;
    }
  }

  double _computeAbsOffset(double qiblaDirection, double heading) =>
      AngleUtils.angularDistance(qiblaDirection, heading);

  QiblaGuidanceKind _resolveGuidanceKind() {
    if (widget.guidanceKind != null) return widget.guidanceKind!;
    if (widget.isFacing) return QiblaGuidanceKind.facing;
    if (widget.phoneHeading == null) return QiblaGuidanceKind.waitingForHeading;
    return AngleUtils.shortestTurn(widget.direction - widget.phoneHeading!) >
            AppConstants.zero
        ? QiblaGuidanceKind.turnRight
        : QiblaGuidanceKind.turnLeft;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveKind = _resolveGuidanceKind();
    final showKaabaBadge =
        effectiveKind == QiblaGuidanceKind.facing ||
        effectiveKind == QiblaGuidanceKind.turnRight ||
        effectiveKind == QiblaGuidanceKind.turnLeft;

    final targetHeading = _animatedHeading;
    final qiblaDirection = widget.direction;
    final targetApproach = (widget.isFacing || _isApproaching)
        ? AppConstants.one
        : AppConstants.zero;

    final activeColor = context.colors.iconBrand;
    final neutralColor = context.colors.iconNeutral;
    final backgroundColor = context.colors.scaffoldBackgroundColor;
    final cardinalTextColor = context.colors.textPrimary;

    const diameter = QiblaUiConstants.dialDiameter;
    const radius = diameter * AppConstants.half50;
    const ringR = radius * QiblaUiConstants.ringRadiusRatio;

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: diameter,
          height: diameter,
          child: AppAnimatedValue(
            value: targetApproach,
            duration: AppDurations.ms150,
            builder: (context, approachFactor) => AppAnimatedValue(
              value: targetHeading,
              duration: AppDurations.ms150,
              builder: (context, animatedVal) {
                final normalizedHeading = AngleUtils.normalize(animatedVal);
                final needleOffsetRad =
                    AngleUtils.shortestTurn(
                      qiblaDirection - normalizedHeading,
                    ) *
                    AngleUtils.degToRad;

                final badgeCenterX = radius + ringR * math.sin(needleOffsetRad);
                final badgeCenterY = radius - ringR * math.cos(needleOffsetRad);

                return Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Semantics(
                      label: context.l10n.qiblaCompassSemantics,
                      container: true,
                      child: ExcludeSemantics(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            size: const Size(diameter, diameter),
                            painter: CompassDialPainter(
                              heading: normalizedHeading,
                              qiblaDirection: qiblaDirection,
                              guidanceKind: effectiveKind,
                              approachFactor: approachFactor,
                              activeColor: activeColor,
                              neutralColor: neutralColor,
                              backgroundColor: backgroundColor,
                              cardinalTextColor: cardinalTextColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (showKaabaBadge)
                      Positioned(
                        left: badgeCenterX - QiblaUiConstants.kaabaBadgeRadius,
                        top: badgeCenterY - QiblaUiConstants.kaabaBadgeRadius,
                        child: CompassKaabaIcon(
                          isHighlighted:
                              effectiveKind == QiblaGuidanceKind.facing,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
