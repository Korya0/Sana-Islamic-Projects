import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_prev_next_bar.dart';
import 'package:sana/features/adhkar/presentation/utils/dhikr_preview.dart';

/// Previous/next navigation between saved tasbeeh items, compact enough to
/// sit beside the stats card. [currentIndex] is zero-based.
class TasbeehItemsNav extends StatelessWidget {
  const TasbeehItemsNav({
    required this.currentIndex,
    required this.total,
    required this.onPrevious,
    required this.onNext,
    this.previousText,
    this.nextText,
    super.key,
  });

  final int currentIndex;
  final int total;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  /// Text of the neighbouring saved tasbeeh, previewed in its label.
  final String? previousText;
  final String? nextText;

  bool get _canGoPrevious => currentIndex > 0;

  bool get _canGoNext => currentIndex < total - 1;

  @override
  Widget build(BuildContext context) {
    return AppPrevNextBar(
      center: Text(
        context.l10n.tasbeehItemsProgress(currentIndex + 1, total),
        textAlign: TextAlign.center,
        maxLines: AppConstants.max1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.font12W500Secondary(context),
      ),
      onPrevious: _canGoPrevious ? onPrevious : null,
      onNext: _canGoNext ? onNext : null,
      previousLabel: _canGoPrevious && previousText != null
          ? dhikrPreview(previousText!)
          : null,
      nextLabel: _canGoNext && nextText != null
          ? dhikrPreview(nextText!)
          : null,
      previousKey: const ValueKey('tasbeeh_previous'),
      nextKey: const ValueKey('tasbeeh_next'),
    );
  }
}
