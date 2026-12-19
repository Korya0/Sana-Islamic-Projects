import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_bar.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_button.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_progress_bar.dart';

/// Loading state of the reader (ui.md): the real composition with fake
/// data inside [AppSkeleton], so layout and dimensions match by
/// construction when the content arrives.
class AdhkarReaderSkeleton extends StatelessWidget {
  const AdhkarReaderSkeleton({super.key});

  // Fake values for the loading bones only.
  static const int _bonesCompleted = 0;
  static const int _bonesTotal = 1;
  static const int _bonesCount = 0;
  static const int _bonesTarget = 1;

  @override
  Widget build(BuildContext context) {
    // Real l10n sample as fake data: bones keep its realistic length.
    final sample = context.l10n.adhkarFontPreview;
    return AppSkeleton(
      child: Column(
        children: [
          AdhkarReaderProgressBar(
            completed: _bonesCompleted,
            total: _bonesTotal,
            canGoPrevious: false,
            canGoNext: false,
            onPrevious: () {},
            onNext: () {},
          ),
          const AppGap(AppSpacing.s12),
          Expanded(
            child: AdhkarReaderCard(
              text: sample,
              virtue: sample,
              fontSize: AppSpacing.f24,
            ),
          ),
          const AppGap(AppSpacing.s12),
          AdhkarCounterBar(
            count: _bonesCount,
            target: _bonesTarget,
            onIncrement: () {},
            onDecrement: () {},
            onReset: () {},
            resetMessage: context.l10n.adhkarResetCounterMessage,
            actions: [
              AdhkarCounterButton(
                icon: AppIcons.copy,
                label: context.l10n.adhkarCopy,
                size: AppSpacing.icon20,
                onPressed: () {},
              ),
              AdhkarCounterButton(
                icon: AppIcons.play,
                label: context.l10n.adhkarPlayAudio,
                size: AppSpacing.icon20,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
