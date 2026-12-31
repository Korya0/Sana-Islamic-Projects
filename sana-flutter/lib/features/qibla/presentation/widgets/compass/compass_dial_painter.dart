import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/helpers/angle_utils.dart';
import 'package:sana/features/qibla/presentation/constants/qibla_ui_constants.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';

class CompassDialPainter extends CustomPainter {
  CompassDialPainter({
    required this.heading,
    required this.qiblaDirection,
    required this.guidanceKind,
    required this.approachFactor,
    required this.activeColor,
    required this.neutralColor,
    required this.backgroundColor,
    required this.cardinalTextColor,
  });

  final double heading;
  final double qiblaDirection;
  final QiblaGuidanceKind guidanceKind;
  final double approachFactor;
  final Color activeColor;
  final Color neutralColor;
  final Color backgroundColor;
  final Color cardinalTextColor;

  bool get _isFacing => guidanceKind == QiblaGuidanceKind.facing;

  bool get _isWaiting => guidanceKind == QiblaGuidanceKind.waitingForHeading;

  bool get _isPaused =>
      guidanceKind == QiblaGuidanceKind.notFlat ||
      guidanceKind == QiblaGuidanceKind.lowAccuracy;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width * AppConstants.half50,
      size.height * AppConstants.half50,
    );
    final radius = size.width * AppConstants.half50;
    final ringR = radius * QiblaUiConstants.ringRadiusRatio;
    final innerRingR = radius * QiblaUiConstants.innerRingRadiusRatio;
    final needleOffsetDegrees = AngleUtils.shortestTurn(
      qiblaDirection - heading,
    );
    final needleRad = needleOffsetDegrees * AngleUtils.degToRad;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    final dialOpacity = _isWaiting
        ? QiblaUiConstants.waitingDialOpacity
        : _isPaused
        ? QiblaUiConstants.dimmedDialOpacity
        : AppConstants.one;

    final primaryRingColor = (_isWaiting || _isPaused)
        ? neutralColor.withValues(alpha: dialOpacity)
        : _isFacing
        ? activeColor
        : activeColor.withValues(alpha: QiblaUiConstants.nonFacingRingOpacity);

    if (_isFacing) {
      _drawFacingHalo(canvas, ringR);
    }

    // Main outer ring.
    canvas.drawCircle(
      Offset.zero,
      ringR,
      Paint()
        ..color = primaryRingColor
        ..strokeWidth = _isFacing ? AppSpacing.bw2 : AppSpacing.bw1_5
        ..style = PaintingStyle.stroke,
    );

    // Subtle concentric inner ring for architectural watch-dial depth.
    canvas.drawCircle(
      Offset.zero,
      innerRingR,
      Paint()
        ..color = primaryRingColor.withValues(
          alpha: _isFacing
              ? QiblaUiConstants.facingInnerRingOpacity
              : QiblaUiConstants.innerRingOpacity,
        )
        ..strokeWidth = AppSpacing.bw1
        ..style = PaintingStyle.stroke,
    );

    _drawTickMarks(canvas, ringR, needleOffsetDegrees, dialOpacity);
    _drawCardinals(
      canvas,
      radius * QiblaUiConstants.cardinalRadiusRatio,
      dialOpacity,
    );

    if (guidanceKind == QiblaGuidanceKind.lowAccuracy) {
      _drawCalibrationInfinity(canvas);
    } else if (!_isWaiting && !_isPaused) {
      if (!_isFacing) {
        _drawChevronArc(canvas, radius, needleOffsetDegrees);
      }

      canvas.save();
      canvas.rotate(needleRad);
      _drawNeedle(canvas, radius);
      canvas.restore();

      _drawCenterHub(canvas);
    }

    canvas.restore();
  }

  void _drawFacingHalo(Canvas canvas, double ringR) {
    final haloPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              activeColor.withValues(alpha: QiblaUiConstants.haloOuterOpacity),
              activeColor.withValues(alpha: QiblaUiConstants.haloMidOpacity),
              activeColor.withValues(alpha: AppConstants.zero),
            ],
            stops: QiblaUiConstants.haloGradientStops,
          ).createShader(
            Rect.fromCircle(
              center: Offset.zero,
              radius: ringR * QiblaUiConstants.haloRadiusRatio,
            ),
          );

    canvas.drawCircle(
      Offset.zero,
      ringR * QiblaUiConstants.haloRadiusRatio,
      haloPaint,
    );
  }

  void _drawTickMarks(
    Canvas canvas,
    double ringR,
    double needleOffsetDegrees,
    double dialOpacity,
  ) {
    final tickPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final inactiveBase = neutralColor.withValues(
      alpha: (_isWaiting || _isPaused)
          ? dialOpacity * QiblaUiConstants.pausedTickOpacityRatio
          : AppConstants.opacity40,
    );

    for (var i = 0; i < QiblaUiConstants.compassTicks; i++) {
      final isMajor = i % QiblaUiConstants.majorTickInterval == 0;

      // Keep small breathing space under the centered Kaaba icon when facing.
      if (_isFacing) {
        final step = i <= QiblaUiConstants.compassTicks ~/ 2
            ? i
            : i - QiblaUiConstants.compassTicks;
        if (step.abs() < QiblaUiConstants.kaabaClearanceSteps) continue;
      }

      double lit = AppConstants.zero;
      if (_isFacing) {
        final step = i <= QiblaUiConstants.compassTicks ~/ 2
            ? i
            : i - QiblaUiConstants.compassTicks;
        lit = step.abs() <= QiblaUiConstants.facingTickHighlightSteps
            ? QiblaUiConstants.facingTickHighlightOpacity
            : QiblaUiConstants.facingTickIdleOpacity;
      } else if (!_isWaiting && !_isPaused) {
        final tickAngle = AngleUtils.shortestTurn(
          i * QiblaUiConstants.tickAngleStepDegrees,
        );
        final distToNeedle = AngleUtils.angularDistance(
          tickAngle,
          needleOffsetDegrees,
        );
        if (distToNeedle <= QiblaUiConstants.turnHighlightWindowDegrees) {
          lit =
              ((QiblaUiConstants.turnHighlightWindowDegrees - distToNeedle) /
                  QiblaUiConstants.turnHighlightWindowDegrees) *
              QiblaUiConstants.turnTickPeakOpacity *
              (QiblaUiConstants.turnTickBaseOpacity +
                  QiblaUiConstants.turnTickApproachWeight * approachFactor);
        }
      }

      final angle =
          i * QiblaUiConstants.tickAngleStepDegrees * AngleUtils.degToRad;
      tickPaint
        ..color = Color.lerp(inactiveBase, activeColor, lit)!
        ..strokeWidth = isMajor ? AppSpacing.bw1_5 : AppSpacing.bw1;

      final tickLength = isMajor ? AppSpacing.h10 : AppSpacing.s6;
      final endR = ringR - QiblaUiConstants.tickOuterInset;
      final startR = endR - tickLength;

      canvas.drawLine(
        Offset(startR * math.sin(angle), -startR * math.cos(angle)),
        Offset(endR * math.sin(angle), -endR * math.cos(angle)),
        tickPaint,
      );
    }
  }

  void _drawCardinals(Canvas canvas, double cardinalR, double dialOpacity) {
    final baseAlpha = (_isWaiting || _isPaused)
        ? dialOpacity
        : QiblaUiConstants.normalCardinalOpacity;
    final rotationOffset = (_isWaiting || _isPaused)
        ? AppConstants.zero
        : -heading;

    for (final (label, angleDeg) in QiblaUiConstants.cardinalDirections) {
      final effectiveDeg = angleDeg + rotationOffset;
      final rad = effectiveDeg * AngleUtils.degToRad;
      final pos = Offset(cardinalR * math.sin(rad), -cardinalR * math.cos(rad));

      final isNorth = angleDeg == AppConstants.zero;
      final color = (!(_isWaiting || _isPaused) && isNorth && _isFacing)
          ? activeColor
          : cardinalTextColor.withValues(alpha: baseAlpha);

      final textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: _cardinalLabelStyle(color: color, isNorth: isNorth),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        pos - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  void _drawChevronArc(
    Canvas canvas,
    double radius,
    double needleOffsetDegrees,
  ) {
    final absAngle = needleOffsetDegrees.abs();
    if (absAngle < QiblaUiConstants.minChevronArcDegrees) return;

    final sign = needleOffsetDegrees >= 0 ? 1.0 : -1.0;
    final arcSpan = absAngle.clamp(
      QiblaUiConstants.minChevronArcDegrees,
      QiblaUiConstants.maxChevronArcDegrees,
    );
    final arcR = radius * QiblaUiConstants.chevronArcRadiusRatio;

    // Leave a neat gap just before the Kaaba icon.
    final endDeg = (arcSpan - QiblaUiConstants.chevronEndGapDegrees).clamp(
      QiblaUiConstants.chevronMinimumEndDegrees,
      arcSpan,
    );
    final count = (endDeg / QiblaUiConstants.chevronStepDegrees).floor().clamp(
      QiblaUiConstants.chevronMinimumCount,
      QiblaUiConstants.chevronMaximumCount,
    );

    final chevronPaint = Paint()
      ..strokeWidth = QiblaUiConstants.chevronStrokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < count; i++) {
      final t = i / (count - AppConstants.one);
      final deg =
          sign *
          (QiblaUiConstants.chevronStartDegrees +
              t * (endDeg - QiblaUiConstants.chevronStartDegrees));
      final rad = deg * AngleUtils.degToRad;

      final opacity =
          (QiblaUiConstants.chevronStartOpacity +
              QiblaUiConstants.chevronTravelOpacity * t) *
          (QiblaUiConstants.chevronApproachBaseOpacity +
              QiblaUiConstants.chevronApproachWeight * approachFactor);
      chevronPaint.color = activeColor.withValues(alpha: opacity);

      canvas.save();
      canvas.translate(arcR * math.sin(rad), -arcR * math.cos(rad));
      // Orient chevron tangent along the direction of rotation toward Kaaba.
      canvas.rotate(rad);
      const s = QiblaUiConstants.chevronHalfSize;
      final path = Path();
      if (sign > 0) {
        path
          ..moveTo(-s * QiblaUiConstants.chevronWingOffsetRatio, -s)
          ..lineTo(s * QiblaUiConstants.chevronTipOffsetRatio, 0)
          ..lineTo(-s * QiblaUiConstants.chevronWingOffsetRatio, s);
      } else {
        path
          ..moveTo(s * QiblaUiConstants.chevronWingOffsetRatio, -s)
          ..lineTo(-s * QiblaUiConstants.chevronTipOffsetRatio, 0)
          ..lineTo(s * QiblaUiConstants.chevronWingOffsetRatio, s);
      }
      canvas.drawPath(path, chevronPaint);
      canvas.restore();
    }
  }

  void _drawNeedle(Canvas canvas, double radius) {
    final tipR = radius * QiblaUiConstants.needleTipRatio;
    final tailR = radius * QiblaUiConstants.needleTailRatio;
    const halfW = QiblaUiConstants.needleHalfWidth;

    // Tapered watch-style upper pointer.
    final upper = Path()
      ..moveTo(0, -tipR)
      ..lineTo(halfW, 0)
      ..lineTo(0, -QiblaUiConstants.needleCenterNotch)
      ..lineTo(-halfW, 0)
      ..close();
    canvas.drawPath(
      upper,
      Paint()
        ..color = activeColor
        ..style = PaintingStyle.fill,
    );

    // Subtle counter-weight lower tail for compass balance.
    final lower = Path()
      ..moveTo(0, tailR)
      ..lineTo(halfW * QiblaUiConstants.needleTailHalfWidthRatio, 0)
      ..lineTo(0, QiblaUiConstants.needleCenterNotch)
      ..lineTo(-halfW * QiblaUiConstants.needleTailHalfWidthRatio, 0)
      ..close();
    canvas.drawPath(
      lower,
      Paint()
        ..color = activeColor.withValues(
          alpha: _isFacing
              ? QiblaUiConstants.facingNeedleTailOpacity
              : QiblaUiConstants.needleTailOpacity,
        )
        ..style = PaintingStyle.fill,
    );
  }

  void _drawCenterHub(Canvas canvas) {
    canvas.drawCircle(
      Offset.zero,
      QiblaUiConstants.centerHubRadius,
      Paint()
        ..color = backgroundColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      Offset.zero,
      QiblaUiConstants.centerHubRadius,
      Paint()
        ..color = activeColor
        ..strokeWidth = AppSpacing.bw1_5
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(
      Offset.zero,
      QiblaUiConstants.centerHubCoreRadius,
      Paint()
        ..color = activeColor
        ..style = PaintingStyle.fill,
    );
  }

  void _drawCalibrationInfinity(Canvas canvas) {
    const w = QiblaUiConstants.calibrationIconWidth / 2;
    const h = QiblaUiConstants.calibrationIconHeight / 2;

    final path = Path()
      ..moveTo(0, 0)
      ..cubicTo(
        w * QiblaUiConstants.calibrationCurveWidthRatio,
        -h,
        w,
        -h,
        w,
        0,
      )
      ..cubicTo(w, h, w * QiblaUiConstants.calibrationCurveWidthRatio, h, 0, 0)
      ..cubicTo(
        -w * QiblaUiConstants.calibrationCurveWidthRatio,
        -h,
        -w,
        -h,
        -w,
        0,
      )
      ..cubicTo(
        -w,
        h,
        -w * QiblaUiConstants.calibrationCurveWidthRatio,
        h,
        0,
        0,
      );

    canvas.drawPath(
      path,
      Paint()
        ..color = neutralColor.withValues(
          alpha: QiblaUiConstants.calibrationOpacity,
        )
        ..strokeWidth = QiblaUiConstants.calibrationStrokeWidth
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  TextStyle _cardinalLabelStyle({required Color color, required bool isNorth}) {
    return AppTextStyles.font12CardinalLabel(
      color: color,
      isNorth: isNorth,
    ).copyWith(letterSpacing: AppConstants.cardinalLetterSpacing);
  }

  @override
  bool shouldRepaint(covariant CompassDialPainter oldDelegate) =>
      heading != oldDelegate.heading ||
      qiblaDirection != oldDelegate.qiblaDirection ||
      guidanceKind != oldDelegate.guidanceKind ||
      approachFactor != oldDelegate.approachFactor ||
      activeColor != oldDelegate.activeColor ||
      neutralColor != oldDelegate.neutralColor ||
      backgroundColor != oldDelegate.backgroundColor ||
      cardinalTextColor != oldDelegate.cardinalTextColor;
}
