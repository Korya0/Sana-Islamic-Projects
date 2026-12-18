import 'package:flutter/material.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/qibla_compass.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_message_card.dart';

class QiblaCompassContent extends StatelessWidget {
  const QiblaCompassContent({required this.state, super.key});

  final QiblaCompass state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final qibla = state.entity;

    final (String title, String subtitle) = switch (state.guidanceKind) {
      QiblaGuidanceKind.facing => (l10n.qiblaFacing, l10n.qiblaHoldInDirection),
      QiblaGuidanceKind.lowAccuracy => (
        l10n.qiblaLowAccuracy,
        l10n.qiblaFlatSurfaceGuidance,
      ),
      QiblaGuidanceKind.notFlat => (
        l10n.qiblaPlaceFlat,
        l10n.qiblaFlatSurfaceGuidance,
      ),
      QiblaGuidanceKind.waitingForHeading => (
        l10n.qiblaWaitingForHeading,
        l10n.qiblaWaitingForHeadingGuidance,
      ),
      QiblaGuidanceKind.turnRight => (
        l10n.qiblaTurnRight,
        l10n.qiblaTurnGuidance,
      ),
      QiblaGuidanceKind.turnLeft => (
        l10n.qiblaTurnLeft,
        l10n.qiblaTurnGuidance,
      ),
    };

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          child: QiblaMessageCard(
            title: title,
            subtitle: subtitle,
            tone: state.guidanceTone,
            remainingDegrees: qibla.phoneHeading == null
                ? null
                : qibla.remainingDegrees,
          ),
        ),
        const AppGap(AppSpacing.s24),
        Expanded(
          child: QiblaCompassDial(
            direction: qibla.direction,
            phoneHeading: qibla.phoneHeading,
            isFacing: qibla.isFacing,
          ),
        ),
      ],
    );
  }
}
