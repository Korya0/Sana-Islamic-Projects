import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_bar.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_card.dart';

/// Loading state of the reader (ui.md): the real list card with fake data
/// inside [AppSkeleton], so layout and dimensions match by construction when
/// the content arrives.
class AdhkarReaderSkeleton extends StatelessWidget {
  const AdhkarReaderSkeleton({super.key});

  // Fake values for the loading bones only.
  static const int _items = 3;
  static const int _bonesCount = 0;
  static const int _bonesTarget = 1;

  @override
  Widget build(BuildContext context) {
    // Real l10n sample as fake data: bones keep its realistic length.
    final sample = context.l10n.adhkarFontPreview;
    return AppSkeleton(
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          context.screenPaddingX,
          AppSpacing.s12,
          context.screenPaddingX,
          0,
        ),
        child: Column(
          children: [
            for (var index = 0; index < _items; index++) ...[
              if (index > 0) const AppGap(AppSpacing.s12),
              AdhkarReaderCard(
                text: sample,
                virtue: index == 0 ? sample : null,
                fontSize: AppSpacing.f24,
                footer: AdhkarCounterBar(
                  count: _bonesCount,
                  target: _bonesTarget,
                  onIncrement: () {},
                  onDecrement: () {},
                  onReset: () {},
                  resetMessage: context.l10n.adhkarResetCounterMessage,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
