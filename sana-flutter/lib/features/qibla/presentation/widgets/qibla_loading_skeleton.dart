import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/qibla_compass_dial.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_compass_layout.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_guidance_header.dart';

class QiblaLoadingSkeleton extends StatelessWidget {
  const QiblaLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final (title, subtitle) = QiblaGuidanceKind.waitingForHeading.message(
      context.l10n,
    );

    return ExcludeSemantics(
      child: AppSkeleton(
        child: QiblaCompassLayout(
          guidanceHeader: Skeleton.keep(
            child: QiblaGuidanceHeader(
              title: title,
              subtitle: subtitle,
              tone: QiblaGuidanceTone.normal,
              remainingDegrees: null,
            ),
          ),
          dial: const QiblaCompassDial(
            direction: AppConstants.zero,
            phoneHeading: null,
            isFacing: false,
          ),
        ),
      ),
    );
  }
}
