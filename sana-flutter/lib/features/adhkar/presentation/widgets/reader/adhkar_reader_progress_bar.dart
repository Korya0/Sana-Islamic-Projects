import 'package:flutter/material.dart';

import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_prev_next_bar.dart';
import 'package:sana/features/adhkar/presentation/utils/dhikr_preview.dart';

/// Progress strip above the reader card (spec Part 1): previous/next
/// controls around the read/total label. The side labels preview the dhikr
/// they lead to; the label itself is plain text, no dotted strip.
class AdhkarReaderProgressBar extends StatelessWidget {
  const AdhkarReaderProgressBar({
    required this.completed,
    required this.total,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    this.previousText,
    this.nextText,
    super.key,
  });

  final int completed;
  final int total;
  final bool canGoPrevious;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  /// Text of the dhikr each side would open, previewed in its label.
  final String? previousText;
  final String? nextText;

  @override
  Widget build(BuildContext context) {
    final previous = previousText;
    final next = nextText;
    return AppPrevNextBar(
      center: Text(
        context.l10n.adhkarReadProgress(completed, total),
        textAlign: TextAlign.center,
        style: AppTextStyles.font12W500Secondary(context),
      ),
      onPrevious: canGoPrevious ? onPrevious : null,
      onNext: canGoNext ? onNext : null,
      previousLabel: canGoPrevious && previous != null
          ? dhikrPreview(previous)
          : null,
      nextLabel: canGoNext && next != null ? dhikrPreview(next) : null,
      previousKey: const ValueKey('adhkar_previous'),
      nextKey: const ValueKey('adhkar_next'),
    );
  }
}
