import 'package:flutter/material.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/widgets/app_gap.dart';

/// Shared compass-screen layout: the guidance card on top and the dial
/// filling the remaining height.
class QiblaCompassLayout extends StatelessWidget {
  const QiblaCompassLayout({
    required this.messageCard,
    required this.dial,
    super.key,
  });

  final Widget messageCard;
  final Widget dial;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      // Breathing room under the app bar: the card never sits flush on it.
      const AppGap(AppSpacing.s12),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
        child: messageCard,
      ),
      const AppGap(AppSpacing.s24),
      Expanded(child: dial),
    ],
  );
}
