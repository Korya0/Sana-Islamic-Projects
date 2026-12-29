import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';

/// Draws a thin line under [child] that sweeps from the start edge to the
/// end and retracts, then rests for a random pause before sweeping again,
/// to pull the eye (a preset chip, an enabled save action, the pick-time
/// action). The line's space is always reserved, so activating or finishing
/// never shifts the layout. Under reduce motion the line is drawn fully but
/// statically (no sweep), so the affordance stays visible without motion.
/// On web the sweep is disabled because it targets touch-first affordances.
class AppUnderlineSweep extends StatefulWidget {
  const AppUnderlineSweep({
    required this.child,
    this.active = true,
    this.color,
    this.thickness = AppSpacing.bw2,
    this.gap = AppSpacing.s2,
    this.seed,
    super.key,
  });

  final Widget child;

  /// When false the line stays hidden (its space is still reserved).
  final bool active;

  final Color? color;
  final double thickness;

  /// Space between the child and the line.
  final double gap;

  /// Fixes the random pauses between sweeps (tests).
  final int? seed;

  @override
  State<AppUnderlineSweep> createState() => _AppUnderlineSweepState();
}

class _AppUnderlineSweepState extends State<AppUnderlineSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.ms1600,
  )..addStatusListener(_handleStatus);
  late final math.Random _random = math.Random(widget.seed);

  // Pause tuning between sweeps, as a fraction of the cycle.
  static const double _pauseStart = 0.15;
  static const double _pauseMin = 0.05;
  static const double _pauseSpan = 0.2;

  double _pauseFraction = _pauseStart;
  bool _reduceMotion = false;
  bool _needsStart = true;
  Timer? _pauseTimer;

  @override
  void initState() {
    super.initState();
    // Reduce motion is only readable from the context, so the start waits
    // for didChangeDependencies.
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = context.shouldReduceMotion;
    if (reduceMotion != _reduceMotion || _needsStart) {
      _reduceMotion = reduceMotion;
      _needsStart = false;
      _sync();
    }
  }

  @override
  void didUpdateWidget(AppUnderlineSweep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) _sync();
  }

  @override
  void dispose() {
    _pauseTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _sync() {
    _pauseTimer?.cancel();
    if (!widget.active || kIsWeb || _reduceMotion) {
      _controller.stop();
      _controller.value = 0;
      return;
    }
    _pauseFraction = _nextPause();
    _controller.forward(from: 0);
  }

  double _nextPause() => _pauseMin + _random.nextDouble() * _pauseSpan;

  void _handleStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    if (!widget.active || kIsWeb || _reduceMotion) return;
    // A timer (not a chained animation) leaves no frame scheduled during the
    // pause, so widget tests can settle between sweeps.
    _pauseTimer = Timer(
      Duration(
        milliseconds:
            AppDurations.ms400.inMilliseconds +
            (_random.nextDouble() *
                    (AppDurations.ms800.inMilliseconds -
                        AppDurations.ms400.inMilliseconds))
                .round(),
      ),
      () {
        if (!mounted || !widget.active || kIsWeb || _reduceMotion) return;
        _pauseFraction = _nextPause();
        _controller.forward(from: 0);
      },
    );
  }

  /// 0 -> 1 while drawing to the end, then 1 -> 0 while retracting; the
  /// remainder of the cycle is the random pause.
  double get _progress {
    if (kIsWeb) return 0;
    if (_reduceMotion) return 1;
    final value = _controller.value;
    final moving = 1 - _pauseFraction;
    if (value <= 0 || value >= moving) return 0;
    final half = moving / 2;
    return value <= half ? value / half : 1 - (value - half) / half;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: AlignmentDirectional.topCenter,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            bottom: widget.gap + widget.thickness,
          ),
          child: widget.child,
        ),
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 0,
          height: widget.thickness,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              painter: _UnderlinePainter(
                progress: _progress,
                color: widget.color ?? context.colors.primary,
                isRtl: context.directionality == TextDirection.rtl,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UnderlinePainter extends CustomPainter {
  const _UnderlinePainter({
    required this.progress,
    required this.color,
    required this.isRtl,
  });

  final double progress;
  final Color color;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || size.width <= 0) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height
      ..strokeCap = StrokeCap.round;
    final drawn = size.width * progress;
    final centerY = size.height / 2;
    final start = isRtl ? size.width : 0.0;
    final end = isRtl ? size.width - drawn : drawn;
    canvas.drawLine(Offset(start, centerY), Offset(end, centerY), paint);
  }

  @override
  bool shouldRepaint(_UnderlinePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.isRtl != isRtl;
}
