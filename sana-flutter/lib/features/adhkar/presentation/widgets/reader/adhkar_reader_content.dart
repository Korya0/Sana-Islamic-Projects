import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/clipboard_copy.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/animations/app_cross_fade.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_state.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_copy_text.dart';
import 'package:sana/features/adhkar/presentation/utils/reading_font_sizes.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_bar.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_button.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_progress_bar.dart';

/// Loaded reader body: progress strip, the focused zikr card, and the
/// counting bar (spec Part 1).
class AdhkarReaderContent extends StatelessWidget {
  const AdhkarReaderContent({required this.state, super.key});

  final ReaderLoaded state;

  @override
  Widget build(BuildContext context) {
    final item = state.currentItem;
    if (item == null) {
      return AppStateContent(
        icon: AppIcons.empty,
        title: context.l10n.adhkarEmptyItems,
        buttonLabel: context.l10n.adhkarBack,
        onPressed: () => context.pop(),
        variant: AppStateVariant.inline,
      );
    }
    final cubit = context.read<ReaderCubit>();
    final fontSize = ReadingFontSizes.scale[state.settings.fontSizeStep];
    return Column(
      children: [
        AdhkarReaderProgressBar(
          completed: state.completedItems,
          total: state.totalItems,
          canGoPrevious: state.currentIndex > 0,
          canGoNext: _nextIndex(state) != null,
          onPrevious: cubit.previous,
          onNext: cubit.next,
          previousText: state.currentIndex > 0
              ? state.items[state.currentIndex - 1].text
              : null,
          nextText: switch (_nextIndex(state)) {
            final int index => state.items[index].text,
            null => null,
          },
        ),
        const AppGap(AppSpacing.s12),
        Expanded(
          child: AppCrossFade(
            expand: true,
            child: AdhkarReaderCard(
              key: ValueKey<int>(item.id),
              text: item.text,
              virtue: item.description,
              fontSize: fontSize,
            ),
          ),
        ),
        const AppGap(AppSpacing.s12),
        AdhkarCounterBar(
          count: state.currentCount,
          target: item.targetCount,
          onIncrement: cubit.increment,
          onDecrement: cubit.decrement,
          onReset: cubit.resetCurrent,
          resetMessage: context.l10n.adhkarResetCounterMessage,
          actions: [
            AdhkarCounterButton(
              key: const ValueKey('adhkar_copy_chip'),
              icon: AppIcons.copy,
              label: context.l10n.adhkarCopy,
              size: AppSpacing.icon20,
              onPressed: () => unawaited(_copy(context, item)),
            ),
            if (item.audioAsset != null)
              AdhkarCounterButton(
                key: const ValueKey('adhkar_playback_chip'),
                icon: state.isPlaying ? AppIcons.pause : AppIcons.play,
                label: state.isPlaying
                    ? context.l10n.adhkarPauseAudio
                    : context.l10n.adhkarPlayAudio,
                size: AppSpacing.icon20,
                onPressed: () => unawaited(cubit.togglePlayback()),
              ),
          ],
        ),
      ],
    );
  }

  /// Where the next action lands (the cubit's rule): the following item, or
  /// the first incomplete one when at the end; null when next does nothing.
  int? _nextIndex(ReaderLoaded state) {
    final next = state.currentIndex + 1;
    if (next < state.items.length) return next;
    final firstIncomplete = state.firstIncompleteIndex;
    if (firstIncomplete == -1 || firstIncomplete == state.currentIndex) {
      return null;
    }
    return firstIncomplete;
  }

  Future<void> _copy(BuildContext context, AzkarItem item) async {
    final text = buildAdhkarCopyText(
      categoryTitle: state.categoryTitle,
      zikrText: item.text,
      virtueLabel: context.l10n.adhkarVirtue,
      virtue: item.description,
    );
    final copied = await copyTextToClipboard(text);
    if (!context.mounted) return;
    if (!copied) {
      AppToast.show(
        context,
        context.l10n.adhkarCopyError,
        type: AppToastType.error,
      );
    }
  }
}
