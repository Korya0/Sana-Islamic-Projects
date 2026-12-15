import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';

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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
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
    final sweep = (_controller.value / AppConstants.sweep80).clamp(
      AppConstants.p0,
      AppConstants.p1,
    );
    final band = bounds.width * AppConstants.band50;
    final travel = -band + sweep * (bounds.width + band);
    final dx = context.directionality == TextDirection.rtl
        ? bounds.width - band - travel
        : travel;
    return LinearGradient(
      colors: [
        AppColorsCommon.white.withValues(alpha: AppConstants.p0),
        AppColorsCommon.white.withValues(alpha: AppConstants.peak100),
        AppColorsCommon.white.withValues(alpha: AppConstants.p0),
      ],
    ).createShader(Rect.fromLTWH(dx, bounds.top, band, bounds.height));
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
