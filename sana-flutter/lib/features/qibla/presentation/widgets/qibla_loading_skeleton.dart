import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/qibla_compass.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_message_card.dart';

class QiblaLoadingSkeleton extends StatelessWidget {
  const QiblaLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ExcludeSemantics(
      child: AppSkeleton(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              child: QiblaMessageCard(
                title: l10n.qiblaWaitingForHeading,
                subtitle: l10n.qiblaWaitingForHeadingGuidance,
                tone: QiblaGuidanceTone.normal,
                remainingDegrees: null,
              ),
            ),
            const AppGap(AppSpacing.s24),
            const Expanded(
              child: QiblaCompassDial(
                direction: AppConstants.p0,
                phoneHeading: null,
                isFacing: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
