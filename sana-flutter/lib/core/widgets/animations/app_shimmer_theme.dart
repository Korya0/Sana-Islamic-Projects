import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';

// Shimmer glow settings, tunable from the app root via AppTheme.
class AppShimmerTheme extends ThemeExtension<AppShimmerTheme> {
  const AppShimmerTheme({
    required this.color,
    required this.peakAlpha,
    required this.duration,
    required this.bandFactor,
    required this.sweepFactor,
  });

  static const defaults = AppShimmerTheme(
    color: AppColorsCommon.white,
    // Soft highlight: visible but not distracting.
    peakAlpha: AppConstants.peak22,
    duration: AppDurations.ms1600,
    bandFactor: AppConstants.band50,
    sweepFactor: AppConstants.sweep80,
  );

  final Color color;
  final double peakAlpha;
  final Duration duration;
  final double bandFactor;
  final double sweepFactor;

  @override
  AppShimmerTheme copyWith({
    Color? color,
    double? peakAlpha,
    Duration? duration,
    double? bandFactor,
    double? sweepFactor,
  }) {
    return AppShimmerTheme(
      color: color ?? this.color,
      peakAlpha: peakAlpha ?? this.peakAlpha,
      duration: duration ?? this.duration,
      bandFactor: bandFactor ?? this.bandFactor,
      sweepFactor: sweepFactor ?? this.sweepFactor,
    );
  }

  @override
  AppShimmerTheme lerp(ThemeExtension<AppShimmerTheme>? other, double t) {
    if (other is! AppShimmerTheme) return this;
    return AppShimmerTheme(
      color: Color.lerp(color, other.color, t)!,
      peakAlpha: lerpDouble(peakAlpha, other.peakAlpha, t)!,
      duration: t < AppConstants.half50 ? duration : other.duration,
      bandFactor: lerpDouble(bandFactor, other.bandFactor, t)!,
      sweepFactor: lerpDouble(sweepFactor, other.sweepFactor, t)!,
    );
  }
}
