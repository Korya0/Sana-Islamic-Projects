import 'package:flutter/material.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_number_formatter.dart';
import 'package:sana/features/qibla/domain/utils/qibla_calculator.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/qibla_compass_dial.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_compass_layout.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_guidance_header.dart';

class QiblaCompassContent extends StatelessWidget {
  const QiblaCompassContent({required this.state, super.key});

  final QiblaCompass state;

  @override
  Widget build(BuildContext context) {
    final qibla = state.entity;
    final kind = state.guidanceKind;
    final (title, subtitle) = kind.message(context.l10n);

    final distanceKm = QiblaCalculator.calculateDistanceKm(
      latitude: qibla.location.latitude,
      longitude: qibla.location.longitude,
    ).round();

    return QiblaCompassLayout(
      guidanceHeader: QiblaGuidanceHeader(
        title: title,
        subtitle: subtitle,
        tone: state.guidanceTone,
        guidanceKind: kind,
        remainingDegrees: qibla.phoneHeading == null
            ? null
            : qibla.remainingDegrees,
      ),
      dial: QiblaCompassDial(
        direction: qibla.direction,
        phoneHeading: qibla.phoneHeading,
        isFacing: qibla.isFacing,
        guidanceKind: kind,
      ),
      footer: switch (kind) {
        QiblaGuidanceKind.facing ||
        QiblaGuidanceKind.turnRight ||
        QiblaGuidanceKind.turnLeft => _QiblaFooterIndicator(
          distanceKm: distanceKm,
        ),
        _ => null,
      },
    );
  }
}

class _QiblaFooterIndicator extends StatelessWidget {
  const _QiblaFooterIndicator({required this.distanceKm});

  final int distanceKm;

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.qiblaDistanceLabel(AppNumberFormatter.grouped(distanceKm)),
    style: AppTextStyles.font12W500Secondary(context),
  );
}
