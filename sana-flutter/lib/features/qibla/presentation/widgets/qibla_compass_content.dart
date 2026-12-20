import 'package:flutter/material.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/qibla_compass.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_compass_layout.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_message_card.dart';

class QiblaCompassContent extends StatelessWidget {
  const QiblaCompassContent({required this.state, super.key});

  final QiblaCompass state;

  @override
  Widget build(BuildContext context) {
    final qibla = state.entity;
    final (title, subtitle) = state.guidanceKind.message(context.l10n);

    return QiblaCompassLayout(
      messageCard: QiblaMessageCard(
        title: title,
        subtitle: subtitle,
        tone: state.guidanceTone,
        remainingDegrees: qibla.phoneHeading == null
            ? null
            : qibla.remainingDegrees,
      ),
      dial: QiblaCompassDial(
        direction: qibla.direction,
        phoneHeading: qibla.phoneHeading,
        isFacing: qibla.isFacing,
      ),
    );
  }
}
