import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_item.dart';

/// Loading state of the reader (ui.md): renders the real [AdhkarReaderItem]
/// with placeholder data inside [AppSkeleton], so layout and exact dimensions
/// match by construction when content arrives.
class AdhkarReaderSkeleton extends StatelessWidget {
  const AdhkarReaderSkeleton({super.key});

  static const int _bonesCount = 0;
  static const int _bonesTarget = 1;

  @override
  Widget build(BuildContext context) {
    final sampleItem = AzkarItem(
      id: 'skeleton_0',
      text: context.l10n.adhkarFontPreview,
      targetCount: _bonesTarget,
    );
    return AppSkeleton(
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          context.screenPaddingX,
          AppSpacing.s12,
          context.screenPaddingX,
          0,
        ),
        child: AdhkarReaderItem(
          item: sampleItem,
          index: 0,
          count: _bonesCount,
          fontSize: AppSpacing.f24,
          onIncrement: () {},
          onDecrement: () {},
          onReset: () {},
        ),
      ),
    );
  }
}
