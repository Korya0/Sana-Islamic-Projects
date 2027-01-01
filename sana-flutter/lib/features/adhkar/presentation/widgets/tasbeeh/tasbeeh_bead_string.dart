import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/app_colors.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_fonts_family.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_number_formatter.dart';
import 'package:sana/core/widgets/animations/app_motion_controller_builder.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';

/// Photorealistic tilted diagonal teardrop prayer-bead loop (سبحة حقيقية) with
/// an **infinite continuous bead stream**:
/// - Uncounted glossy black onyx beads enter continuously from the **incoming
///   top-right cord** off-screen.
/// - Every single tap or swipe slides the stream forward by **1 exact bead**,
///   turning one onyx bead into brushed warm gold inside the lower bowl with a
///   gentle pendulum sway.
/// - Already-counted gold beads **never clear or reset back to zero** when
///   counting past 33 — they keep flowing smoothly out along the **outgoing
///   top-right cord** off-screen while new onyx beads keep arriving from above.
/// - Strict gesture contract: tap = `+1`, swipe down = strictly `+1` per drag,
///   swipe up = strictly `-1` per drag.
class TasbeehBeadString extends StatefulWidget {
  const TasbeehBeadString({
    required this.count,
    required this.onIncrement,
    required this.onDecrement,
    this.targetCount,
    this.interactiveKey,
    this.doneBadgeKey,
    super.key,
  });

  final int count;
  final int? targetCount;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final Key? interactiveKey;
  final Key? doneBadgeKey;

  @override
  State<TasbeehBeadString> createState() => _TasbeehBeadStringState();
}

class _TasbeehBeadStringState extends State<TasbeehBeadString> {
  static const double _stepThreshold = 26;

  AnimationController? _stepController;
  AnimationController? _shiftController;

  double _dragAccum = 0;
  double _visualShift = 0;
  double _shiftFrom = 0;
  bool _didStepInDrag = false;
  double _stepDirection = 1.0;

  void _onShiftTick() {
    final shiftController = _shiftController;
    if (shiftController == null || !mounted) return;
    setState(() {
      _visualShift =
          _shiftFrom *
          (1 - AppCurves.easeOutCubic.transform(shiftController.value));
    });
  }

  @override
  void didUpdateWidget(TasbeehBeadString oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count) {
      _stepDirection = widget.count >= oldWidget.count ? 1.0 : -1.0;
      _stepController?.forward(from: 0);
    }
  }

  void _triggerIncrement() {
    widget.onIncrement();
  }

  void _triggerDecrement() {
    if (widget.count <= 0) return;
    widget.onDecrement();
  }

  void _handleDragStart(DragStartDetails details) {
    _shiftController?.stop();
    _dragAccum = 0;
    _didStepInDrag = false;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    _shiftController?.stop();
    // Strictly ONE count per swipe gesture (either +1 down or -1 up).
    if (_didStepInDrag) return;

    _dragAccum += details.delta.dy;

    if (_dragAccum >= _stepThreshold) {
      _didStepInDrag = true;
      _triggerIncrement();
      if (!mounted) return;
      _shiftFrom = 0;
      setState(() => _visualShift = 0);
      return;
    }

    if (_dragAccum <= -_stepThreshold) {
      _didStepInDrag = true;
      _triggerDecrement();
      if (!mounted) return;
      _shiftFrom = 0;
      setState(() => _visualShift = 0);
      return;
    }

    if (!mounted) return;
    setState(() {
      _visualShift = (_dragAccum / _stepThreshold).clamp(-1.0, 1.0);
      if (widget.count == 0 && _visualShift < 0) {
        _visualShift = 0;
        _dragAccum = 0;
      }
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    _dragAccum = 0;
    _didStepInDrag = false;
    _shiftFrom = _visualShift;
    if (_shiftFrom.abs() < 0.001) {
      setState(() => _visualShift = 0);
      return;
    }
    _shiftController?.forward(from: 0);
  }

  String _formatCompact(BuildContext context, int value) =>
      AppNumberFormatter.compactLocalized(context.l10n, value);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fullValue = AppNumberFormatter.full(widget.count);
    final target = widget.targetCount;
    final isDone = target != null && widget.count >= target;
    final nextCount = isDone ? 1 : widget.count + 1;
    final increasedValue = AppNumberFormatter.full(nextCount);
    final decreasedValue = widget.count > 0
        ? AppNumberFormatter.full(widget.count - 1)
        : null;
    final compactCurrent = _formatCompact(context, widget.count);
    final targetLabel = target == null
        ? AdhkarLimits.counterInfinity
        : _formatCompact(context, target);

    return AppMotionControllerBuilder(
      duration: AppDurations.ms280,
      curve: AppCurves.easeOutCubic,
      builder: (context, stepController, stepAnimation, _) {
        return AppMotionControllerBuilder(
          duration: AppDurations.ms200,
          onTick: _onShiftTick,
          builder: (context, shiftController, shiftAnimation, _) {
            _stepController = stepController;
            _shiftController = shiftController;

            return LayoutBuilder(
              builder: (context, constraints) {
                final maxWidth = constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : 360.0;
                final maxHeight = constraints.maxHeight.isFinite
                    ? constraints.maxHeight
                    : 380.0;
                final paintSize = Size(
                  math.min(maxWidth, 430.0),
                  math.min(maxHeight, 440.0),
                );

                final bowlCenter = Offset(
                  paintSize.width * 0.44,
                  paintSize.height * 0.64,
                );

                return Semantics(
                  key: widget.interactiveKey,
                  button: true,
                  value: fullValue,
                  increasedValue: increasedValue,
                  decreasedValue: decreasedValue,
                  label: context.l10n.tasbeehTitle,
                  onTap: _triggerIncrement,
                  onIncrease: _triggerIncrement,
                  onDecrease: widget.count > 0 ? _triggerDecrement : null,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _triggerIncrement,
                    onVerticalDragStart: _handleDragStart,
                    onVerticalDragUpdate: _handleDragUpdate,
                    onVerticalDragEnd: _handleDragEnd,
                    child: SizedBox.expand(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: SizedBox(
                          width: paintSize.width,
                          height: paintSize.height,
                          child: AnimatedBuilder(
                            animation: Listenable.merge(<Listenable>[
                              stepAnimation,
                              shiftAnimation,
                            ]),
                            builder: (context, child) {
                              final reduceMotion = context.shouldReduceMotion;
                              final remaining =
                                  !reduceMotion && stepController.isAnimating
                                  ? (1.0 - stepAnimation.value)
                                  : 0.0;

                              final sway =
                                  math.sin(remaining * math.pi * 2) *
                                  remaining *
                                  0.022 *
                                  _stepDirection;

                              final beadSlide =
                                  -remaining * 0.85 * _stepDirection;

                              final tasselSwing =
                                  math.sin(remaining * math.pi * 2.5) *
                                  remaining *
                                  0.15 *
                                  _stepDirection;

                              return Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Transform.rotate(
                                    alignment: const Alignment(0.70, -0.78),
                                    angle: sway,
                                    child: RepaintBoundary(
                                      child: CustomPaint(
                                        size: paintSize,
                                        painter: _ContinuousSebhaPainter(
                                          count: widget.count,
                                          visualShift: _visualShift,
                                          beadSlide: beadSlide,
                                          tasselSwing: tasselSwing,
                                          primaryColor: colors.primary,
                                          isDark: isDark,
                                          colors: colors,
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Calm counter inside the lower bowl.
                                  Positioned(
                                    left: bowlCenter.dx - 78,
                                    top: bowlCenter.dy - 36,
                                    width: 156,
                                    height: 72,
                                    child: Center(
                                      child: ExcludeSemantics(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.baseline,
                                            textBaseline:
                                                TextBaseline.alphabetic,
                                            children: [
                                              Text(
                                                compactCurrent,
                                                style:
                                                    AppTextStyles.font24W700Brand(
                                                      context,
                                                    ).copyWith(
                                                      fontSize: AppSpacing.f42,
                                                      fontWeight: UiFontWeight
                                                          .w500
                                                          .weight,
                                                      height: AppConstants.one,
                                                      letterSpacing: AppConstants
                                                          .letterSpacingTight,
                                                      color: colors.primary,
                                                    ),
                                              ),
                                              const SizedBox(
                                                width: AppSpacing.s5,
                                              ),
                                              Text(
                                                '/ $targetLabel',
                                                style:
                                                    AppTextStyles.font14W500Secondary(
                                                      context,
                                                    ).copyWith(
                                                      fontSize: AppSpacing.f17,
                                                      fontWeight: UiFontWeight
                                                          .w400
                                                          .weight,
                                                      color:
                                                          colors.textSecondary,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _ContinuousSebhaPainter extends CustomPainter {
  const _ContinuousSebhaPainter({
    required this.count,
    required this.visualShift,
    required this.beadSlide,
    required this.tasselSwing,
    required this.primaryColor,
    required this.isDark,
    required this.colors,
  });

  final int count;
  final double visualShift;
  final double beadSlide;
  final double tasselSwing;
  final Color primaryColor;
  final bool isDark;
  final AppColors colors;

  /// Single continuous open cord path:
  /// - **START (s = 0)**: incoming cord off-screen top-right (feeds black onyx beads IN)
  /// - Curves down the left side of the diagonal neck → left shoulder → lower bowl
  ///   (passing the tassel divider at the thumb zone) → right outer belly →
  /// - **END (s = totalLength)**: outgoing cord off-screen top-right (carries counted
  ///   gold beads OUT forever without ever clearing/resetting the loop!)
  Path _buildContinuousCordPath(Size size) {
    final w = size.width;
    final h = size.height;

    return Path()
      // Incoming cord entering from off-screen top-right
      ..moveTo(w * 1.12, h * -0.05)
      ..quadraticBezierTo(w * 0.90, h * 0.05, w * 0.78, h * 0.14)
      // Left side of diagonal neck heading down-left into the bowl
      ..cubicTo(w * 0.68, h * 0.21, w * 0.56, h * 0.31, w * 0.47, h * 0.40)
      // Smooth outward bend forming upper-left shoulder
      ..cubicTo(w * 0.37, h * 0.46, w * 0.24, h * 0.51, w * 0.19, h * 0.61)
      // Left outer belly curving down into the tassel anchor
      ..cubicTo(w * 0.15, h * 0.69, w * 0.17, h * 0.76, w * 0.25, h * 0.80)
      // Bottom bowl curve sweeping right across the thumb zone
      ..cubicTo(w * 0.37, h * 0.90, w * 0.61, h * 0.88, w * 0.69, h * 0.74)
      // Right outer belly curving into the outgoing right side of the neck
      ..cubicTo(w * 0.76, h * 0.61, w * 0.74, h * 0.45, w * 0.79, h * 0.33)
      // Outgoing cord carrying counted gold beads off-screen top-right
      ..cubicTo(w * 0.84, h * 0.21, w * 0.94, h * 0.11, w * 1.16, h * 0.02);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final w = size.width;
    final h = size.height;

    final goldColor = primaryColor;
    final goldLight = Color.lerp(primaryColor, AppColorsCommon.white, 0.5)!;
    final goldDeep = Color.lerp(primaryColor, AppColorsCommon.black, 0.35)!;

    // 1. Continuous open cord path.
    final cordPath = _buildContinuousCordPath(size);
    final metrics = cordPath.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final PathMetric metric = metrics.first;
    final totalLength = metric.length;

    final cordPaint = Paint()
      ..color = goldColor.withValues(alpha: isDark ? 0.56 : 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(cordPath, cordPaint);

    // Tight natural spacing along the cord.
    const totalSlots = 38;
    final spacing = totalLength / totalSlots;
    final beadRadius = (spacing * 0.45).clamp(8.5, 14.0);

    // Transition/active boundary index along the stream:
    // - At count = 0: boundary is past the outgoing end (all beads are onyx).
    // - As count grows from 1..20: gold beads fill the lower bowl and climb
    //   out along the outgoing right cord.
    // - Past 20 (33, 100, 1000, ∞): gold beads KEEP streaming out off-screen
    //   forever while ~10 black onyx beads stay visible entering from the
    //   incoming top-right cord — NEVER emptying or resetting the sebha!
    final int visibleGoldSlots = math.min(count, 26);
    final double goldStartSlot = (totalSlots - visibleGoldSlots).toDouble();
    final double liveGoldStart = (goldStartSlot - visualShift.clamp(-1.0, 1.0))
        .clamp(0.0, totalSlots.toDouble());

    // Fractional slide along the cord for real bead-to-bead flow.
    final slideOffset = (visualShift * 0.9 + beadSlide) * spacing;

    for (var i = 0; i <= totalSlots; i++) {
      final dist = i * spacing + slideOffset;
      if (dist < -beadRadius || dist > totalLength + beadRadius) continue;

      final clampedDist = dist.clamp(0.0, totalLength);
      final tangent = metric.getTangentForOffset(clampedDist);
      if (tangent == null) continue;
      final center = tangent.position;

      // Smoothly transition onyx -> gold across the live boundary.
      final double fill = (i - liveGoldStart + 1.0).clamp(0.0, 1.0);
      final bool isBoundary = fill > 0.02 && fill < 0.99;

      if (fill <= 0.02) {
        _paintOnyxBead(canvas, center, beadRadius * 0.98, colors);
      } else if (isBoundary) {
        _paintOnyxBead(canvas, center, beadRadius * 0.98, colors);
        canvas.saveLayer(
          Rect.fromCircle(center: center, radius: beadRadius * 1.3),
          Paint()..color = AppColorsCommon.white.withValues(alpha: fill),
        );
        _paintGoldBead(
          canvas,
          center,
          beadRadius * (0.98 + fill * 0.04),
          goldColor: goldColor,
          goldLight: goldLight,
          goldDeep: goldDeep,
        );
        canvas.restore();
      } else {
        _paintGoldBead(
          canvas,
          center,
          beadRadius * 1.02,
          goldColor: goldColor,
          goldLight: goldLight,
          goldDeep: goldDeep,
        );
      }
    }

    // 2. Sculpted brass divider bead (شاهد) and tassel anchored at bottom-left.
    final tasselPos = Offset(w * 0.25, h * 0.80);
    _paintTassel(
      canvas,
      tasselPos,
      beadRadius,
      swingAngle: tasselSwing,
      goldColor: goldColor,
      goldLight: goldLight,
      goldDeep: goldDeep,
    );
  }

  void _paintOnyxBead(
    Canvas canvas,
    Offset center,
    double radius,
    AppColors colors,
  ) {
    final shadowPaint = Paint()
      ..color = AppColorsCommon.black.withValues(alpha: isDark ? 0.6 : 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(
      center + const Offset(1, 2.5),
      radius * 0.96,
      shadowPaint,
    );

    final baseColor = colors.surfaceDisabled;
    final midColor = colors.iconDisabled;
    final edgeColor = colors.iconDisabled;

    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.28, -0.32),
        radius: 0.98,
        colors: [AppColorsCommon.white, baseColor, midColor, edgeColor],
        stops: const [0.0, 0.28, 0.68, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bodyPaint);

    final specCenter = center + Offset(-radius * 0.34, -radius * 0.34);
    final specPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AppColorsCommon.white.withValues(alpha: isDark ? 0.52 : 0.85),
              AppColorsCommon.white.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(center: specCenter, radius: radius * 0.38),
          );
    canvas.drawCircle(specCenter, radius * 0.38, specPaint);

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..color = AppColorsCommon.white.withValues(alpha: isDark ? 0.14 : 0.6);
    canvas.drawCircle(center, radius - 0.4, rimPaint);
  }

  void _paintGoldBead(
    Canvas canvas,
    Offset center,
    double radius, {
    required Color goldColor,
    required Color goldLight,
    required Color goldDeep,
  }) {
    final shadowPaint = Paint()
      ..color = AppColorsCommon.black.withValues(alpha: isDark ? 0.55 : 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(
      center + const Offset(0, 2.5),
      radius * 0.96,
      shadowPaint,
    );

    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.32, -0.34),
        radius: 0.95,
        colors: [goldLight, goldColor, goldDeep],
        stops: const [0.0, 0.46, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bodyPaint);

    final specCenter = center + Offset(-radius * 0.30, -radius * 0.32);
    final specPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AppColorsCommon.white.withValues(alpha: 0.44),
              AppColorsCommon.white.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(center: specCenter, radius: radius * 0.32),
          );
    canvas.drawCircle(specCenter, radius * 0.32, specPaint);

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..color = goldLight.withValues(alpha: 0.34);
    canvas.drawCircle(center, radius - 0.4, rimPaint);
  }

  void _paintTassel(
    Canvas canvas,
    Offset anchor,
    double beadRadius, {
    required double swingAngle,
    required Color goldColor,
    required Color goldLight,
    required Color goldDeep,
  }) {
    _paintGoldBead(
      canvas,
      anchor,
      beadRadius * 1.12,
      goldColor: goldColor,
      goldLight: goldLight,
      goldDeep: goldDeep,
    );

    canvas.save();
    canvas.translate(anchor.dx, anchor.dy);
    canvas.rotate(swingAngle);

    const dir = Offset(-0.52, 0.85);
    final perp = Offset(-dir.dy, dir.dx);

    final spacer1 = dir * (beadRadius * 1.55);
    final spacer2 = dir * (beadRadius * 2.25);
    final capTip = dir * (beadRadius * 2.85);

    _paintGoldBead(
      canvas,
      spacer1,
      beadRadius * 0.42,
      goldColor: goldColor,
      goldLight: goldLight,
      goldDeep: goldDeep,
    );
    _paintGoldBead(
      canvas,
      spacer2,
      beadRadius * 0.56,
      goldColor: goldColor,
      goldLight: goldLight,
      goldDeep: goldDeep,
    );

    final tasselLen = beadRadius * 3.1;
    final tasselEnd = capTip + dir * tasselLen;

    const strandCount = 11;
    for (var i = 0; i < strandCount; i++) {
      final frac = (i / (strandCount - 1)) * 2 - 1;
      final start = capTip + perp * (frac * beadRadius * 0.34);
      final end = tasselEnd + perp * (frac * beadRadius * 1.18);
      final mid = (start + end) / 2 + perp * (frac * 1.4);

      final strandColor = Color.lerp(goldDeep, goldLight, 0.5 - frac * 0.32)!;
      final strandPaint = Paint()
        ..color = strandColor.withValues(alpha: 0.92)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;

      final strand = Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, end.dx, end.dy);
      canvas.drawPath(strand, strandPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_ContinuousSebhaPainter oldDelegate) =>
      oldDelegate.count != count ||
      oldDelegate.visualShift != visualShift ||
      oldDelegate.beadSlide != beadSlide ||
      oldDelegate.tasselSwing != tasselSwing ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.isDark != isDark;
}
