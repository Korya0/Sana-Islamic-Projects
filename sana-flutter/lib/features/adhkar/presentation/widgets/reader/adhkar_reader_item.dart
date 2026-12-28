import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_action.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_bar.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_card.dart';

/// One zikr in the reading list: its own counter, decrement, reset, copy, and
/// audio control inside the shared card. A completed card stays in place,
/// dimmed with its check, and keeps counting above the target.
class AdhkarReaderItem extends StatelessWidget {
  const AdhkarReaderItem({
    required this.item,
    required this.index,
    required this.count,
    required this.fontSize,
    required this.isPlaying,
    required this.onIncrement,
    required this.onDecrement,
    required this.onReset,
    required this.onCopy,
    required this.onToggleAudio,
    super.key,
  });

  final AzkarItem item;
  final int index;
  final int count;
  final double fontSize;
  final bool isPlaying;

  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onReset;
  final VoidCallback onCopy;
  final VoidCallback onToggleAudio;

  bool get isComplete => count >= item.targetCount;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: AppDurations.ms200,
      opacity: isComplete ? AppConstants.half50 : AppConstants.p1,
      child: AdhkarReaderCard(
        key: ValueKey('adhkar_item_${item.id}'),
        text: item.text,
        virtue: item.description,
        fontSize: fontSize,
        onTap: onIncrement,
        footer: AdhkarCounterBar(
          count: count,
          target: item.targetCount,
          onIncrement: onIncrement,
          onDecrement: onDecrement,
          onReset: onReset,
          resetMessage: context.l10n.adhkarResetCounterMessage,
          actions: [
            AdhkarCounterAction(
              key: ValueKey('adhkar_copy_$index'),
              icon: AppIcons.copy,
              label: context.l10n.adhkarCopy,
              onPressed: onCopy,
            ),
            if (item.audioAsset != null)
              AdhkarCounterAction(
                key: ValueKey('adhkar_playback_$index'),
                icon: isPlaying ? AppIcons.pause : AppIcons.play,
                label: isPlaying
                    ? context.l10n.adhkarPauseAudio
                    : context.l10n.adhkarPlayAudio,
                onPressed: onToggleAudio,
              ),
          ],
        ),
      ),
    );
  }
}
