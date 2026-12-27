import 'package:flutter/material.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/widgets/app_gap.dart';

/// Shared compass-screen layout: floating guidance header on top, the compass
/// dial centered in the remaining space, and an optional quiet footer slot.
class QiblaCompassLayout extends StatelessWidget {
  const QiblaCompassLayout({
    required this.guidanceHeader,
    required this.dial,
    this.footer,
    super.key,
  });

  final Widget guidanceHeader;
  final Widget dial;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const AppGap(AppSpacing.s16),
      guidanceHeader,
      Expanded(child: dial),
      if (footer != null)
        Padding(
          padding: const EdgeInsetsDirectional.only(
            bottom: AppSpacing.s24,
            start: AppSpacing.s16,
            end: AppSpacing.s16,
          ),
          child: footer,
        )
      else
        const AppGap(AppSpacing.s24),
    ],
  );
}
