import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';

import 'app_shimmer_theme.dart';

class AppShimmer extends StatefulWidget {
  const AppShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.ms1400,
  );
  AppShimmerTheme _settings = AppShimmerTheme.defaults;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _settings =
        Theme.of(context).extension<AppShimmerTheme>() ??
        AppShimmerTheme.defaults;
    if (_controller.duration != _settings.duration) {
      _controller.duration = _settings.duration;
    }
    if (context.shouldReduceMotion) {
      _controller
        ..stop()
        ..value = AppConstants.p0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Shader _bandShader(Rect bounds) {
    final sweep = (_controller.value / _settings.sweepFactor).clamp(
      AppConstants.p0,
      AppConstants.p1,
    );
    final isRtl = context.directionality == TextDirection.rtl;
    final diagonal = math.sqrt(
      bounds.width * bounds.width + bounds.height * bounds.height,
    );
    final bandPx = bounds.width * _settings.bandFactor;
    final halfStop = diagonal == 0 ? AppConstants.p0 : (bandPx / 2) / diagonal;
    final center = -halfStop + sweep * (1 + 2 * halfStop);
    double clamped(double stop) => stop.clamp(AppConstants.p0, AppConstants.p1);
    return LinearGradient(
      begin: isRtl ? Alignment.topRight : Alignment.topLeft,
      end: isRtl ? Alignment.bottomLeft : Alignment.bottomRight,
      colors: [
        _settings.color.withValues(alpha: AppConstants.p0),
        _settings.color.withValues(alpha: _settings.peakAlpha),
        _settings.color.withValues(alpha: AppConstants.p0),
      ],
      stops: [
        clamped(center - halfStop),
        clamped(center),
        clamped(center + halfStop),
      ],
    ).createShader(bounds);
  }

  @override
  Widget build(BuildContext context) {
    final content = IgnorePointer(child: widget.child);
    if (context.shouldReduceMotion) return content;
    return AnimatedBuilder(
      animation: _controller,
      child: content,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: _bandShader,
        child: child,
      ),
    );
  }
}
