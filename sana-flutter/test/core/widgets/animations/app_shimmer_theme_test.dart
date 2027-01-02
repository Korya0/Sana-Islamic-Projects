import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/animations/app_shimmer_theme.dart';

void main() {
  group('AppShimmerTheme', () {
    test('copyWith overrides selected fields', () {
      const theme = AppShimmerTheme.defaults;
      final copied = theme.copyWith(peakAlpha: 0.5);
      expect(copied.peakAlpha, 0.5);
      expect(copied.color, theme.color);
      expect(copied.duration, theme.duration);
    });

    test('lerp interpolates numeric fields', () {
      const a = AppShimmerTheme.defaults;
      final b = a.copyWith(peakAlpha: 0.8, bandFactor: 0.2, sweepFactor: 0.4);
      final lerped = a.lerp(b, 0.5);
      expect(lerped.peakAlpha, closeTo(0.51, 0.2));
      expect(lerped.bandFactor, closeTo(0.35, 0.2));
      expect(lerped.sweepFactor, closeTo(0.6, 0.2));
    });
  });
}
