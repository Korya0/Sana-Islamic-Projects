import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/angle_utils.dart';
import 'package:sana/features/qibla/presentation/constants/qibla_ui_constants.dart';

class CompassDialPainter extends CustomPainter {
  CompassDialPainter({
    required this.heading,
    required this.qiblaDirection,
    required this.isFacing,
    required this.approachFactor,
    required this.activeColor,
    required this.neutralColor,
    required this.backgroundColor,
  });

  static const _degreesToRadians = math.pi / QiblaUiConstants.halfTurn;

  final double heading;
  final double qiblaDirection;
  final bool isFacing;
  final double approachFactor;
  final Color activeColor;
  final Color neutralColor;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width * QiblaUiConstants.half,
      size.height * QiblaUiConstants.half,
    );
    final radius = size.width * QiblaUiConstants.half;
    final needleRad = (qiblaDirection - heading) * _degreesToRadians;
    final needleOffsetDegrees = AngleUtils.shortestTurn(
      qiblaDirection - heading,
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);

    final ringPaint = Paint()
      ..color = activeColor
      ..strokeWidth = AppSpacing.bw2
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(
      Offset.zero,
      radius * QiblaUiConstants.ringRadiusRatio,
      ringPaint,
    );

    _drawTickMarks(canvas, radius, needleOffsetDegrees);

    canvas.save();
    canvas.rotate(needleRad);
    _drawNeedle(canvas, radius);
    canvas.restore();

    _drawCenterHub(canvas);

    canvas.restore();
  }

  void _drawTickMarks(
    Canvas canvas,
    double radius,
    double needleOffsetDegrees,
  ) {
    final tickPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = AppSpacing.bw1
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < QiblaUiConstants.compassTicks; i++) {
      final step = i <= QiblaUiConstants.compassTicks ~/ 2
          ? i
          : i - QiblaUiConstants.compassTicks;
      final distance = step.abs();
      if (distance < QiblaUiConstants.kaabaClearanceSteps) continue;

      final double lit;
      if (isFacing) {
        lit = distance <= QiblaUiConstants.facingHighlightToStep
            ? AppConstants.p1
            : AppConstants.p0;
      } else {
        final tickAngle = step * QiblaUiConstants.tickAngleStepDegrees;
        final aheadDelta = needleOffsetDegrees >= AppConstants.p0
            ? needleOffsetDegrees - tickAngle
            : tickAngle - needleOffsetDegrees;

        final inAheadWindow =
            (step * needleOffsetDegrees) >= AppConstants.p0 &&
            aheadDelta >= -QiblaUiConstants.behindMarginDegrees &&
            aheadDelta <=
                QiblaUiConstants.aheadWindowDegrees +
                    QiblaUiConstants.tickFadeDegrees;

        final reachLit = inAheadWindow
            ? ((QiblaUiConstants.aheadWindowDegrees +
                          QiblaUiConstants.tickFadeDegrees -
                          aheadDelta) /
                      QiblaUiConstants.tickFadeDegrees)
                  .clamp(AppConstants.p0, AppConstants.p1)
            : AppConstants.p0;

        lit = reachLit * approachFactor;
      }

      final angle =
          i * QiblaUiConstants.tickAngleStepDegrees * _degreesToRadians;
      tickPaint.color = Color.lerp(
        neutralColor.withValues(alpha: AppConstants.opacity40),
        activeColor,
        lit,
      )!;

      final startR =
          radius * QiblaUiConstants.ringRadiusRatio -
          AppSpacing.s8 -
          AppSpacing.s4;
      final endR = radius * QiblaUiConstants.ringRadiusRatio - AppSpacing.s4;
      canvas.drawLine(
        Offset(startR * math.sin(angle), -startR * math.cos(angle)),
        Offset(endR * math.sin(angle), -endR * math.cos(angle)),
        tickPaint,
      );
    }
  }

  void _drawNeedle(Canvas canvas, double radius) {
    final paint = Paint()
      ..color = activeColor
      ..strokeWidth = isFacing
          ? QiblaUiConstants.needleWidthFacing
          : QiblaUiConstants.needleWidthNormal
      ..style = PaintingStyle.stroke;

    final tipR = radius * QiblaUiConstants.needleTipRatio;
    const headLength = AppSpacing.s16;
    const headHalfWidth = AppSpacing.s8;

    canvas.drawLine(
      const Offset(0, -AppSpacing.s12),
      Offset(0, -(tipR - headLength)),
      paint,
    );

    final head = Path()
      ..moveTo(0, -tipR)
      ..lineTo(headHalfWidth, -(tipR - headLength * QiblaUiConstants.half))
      ..lineTo(0, -(tipR - headLength))
      ..lineTo(-headHalfWidth, -(tipR - headLength * QiblaUiConstants.half))
      ..close();
    canvas.drawPath(
      head,
      Paint()
        ..color = activeColor
        ..style = PaintingStyle.fill,
    );
  }

  void _drawCenterHub(Canvas canvas) {
    canvas.drawCircle(
      Offset.zero,
      AppSpacing.s12,
      Paint()
        ..color = backgroundColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      Offset.zero,
      AppSpacing.s12,
      Paint()
        ..color = activeColor
        ..strokeWidth = AppSpacing.bw2
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(
      Offset.zero,
      AppSpacing.s4,
      Paint()
        ..color = activeColor
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CompassDialPainter oldDelegate) =>
      heading != oldDelegate.heading ||
      qiblaDirection != oldDelegate.qiblaDirection ||
      isFacing != oldDelegate.isFacing ||
      approachFactor != oldDelegate.approachFactor ||
      activeColor != oldDelegate.activeColor ||
      neutralColor != oldDelegate.neutralColor ||
      backgroundColor != oldDelegate.backgroundColor;
}
