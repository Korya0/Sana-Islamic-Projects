import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_actions_bar.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_progress_bar.dart';

/// Loading state of the reader (ui.md): the real composition with fake
/// data inside [AppSkeleton], so layout and dimensions match by
/// construction when the content arrives.
class AdhkarReaderSkeleton extends StatelessWidget {
  const AdhkarReaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    // Real l10n sample as fake data: bones keep its realistic length.
    final sample = context.l10n.adhkarFontPreview;
    return AppSkeleton(
      child: Column(
        children: [
          AdhkarReaderProgressBar(
            completed: 0,
            total: 1,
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
          AdhkarReaderActionsBar(
            count: 0,
            target: 1,
            onIncrement: () {},
            onDecrement: () {},
            onReset: () {},
            hasAudio: true,
          ),
        ],
      ),
    );
  }
}
