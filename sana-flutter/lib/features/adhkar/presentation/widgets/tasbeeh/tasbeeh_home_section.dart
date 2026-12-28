import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_preset_chips.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_saved_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_stats_row.dart';

/// Tasbeeh section for the adhkar tab (spec Part 2): the section header with
/// the options action, then the presets or the saved gauge card - always
/// directly on the screen, never wrapped in an outer card.
class TasbeehHomeSection extends StatefulWidget {
  const TasbeehHomeSection({
    required this.onPresetSelected,
    required this.onCreatePressed,
    required this.onOptionsPressed,
    required this.onContinuePressed,
    super.key,
  });

  final ValueChanged<String> onPresetSelected;
  final VoidCallback onCreatePressed;
  final VoidCallback onOptionsPressed;
  final VoidCallback onContinuePressed;

  @override
  State<TasbeehHomeSection> createState() => _TasbeehHomeSectionState();
}

class _TasbeehHomeSectionState extends State<TasbeehHomeSection> {
  // Fake values for the loading bones only.
  static const TasbeehProgress _skeletonProgress = TasbeehProgress(
    todayCount: 3,
    bestDayCount: 5,
    streakDays: 2,
  );

  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    // A resume may be the first moment after midnight, so the home card
    // rolls the day over without waiting for a tap.
    _lifecycleListener = AppLifecycleListener(onResume: _refreshDay);
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  void _refreshDay() {
    if (!mounted) return;
    final cubit = context.read<TasbeehCubit>();
    if (!cubit.isClosed) unawaited(cubit.refreshDay());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TasbeehCubit, TasbeehState>(
      buildWhen: (previous, current) => switch ((previous, current)) {
        (final TasbeehLoaded before, final TasbeehLoaded after) =>
          before.selectedId != after.selectedId ||
              before.progress != after.progress ||
              !listEquals(before.items, after.items),
        _ => previous.runtimeType != current.runtimeType,
      },
      builder: (context, state) {
        final selected = state is TasbeehLoaded ? state.selected : null;
        final progress = state is TasbeehLoaded
            ? state.progress
            : _skeletonProgress;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSectionHeader(
              title: context.l10n.tasbeehTitle,
              trailing: AppIconButton(
                icon: AppIcons.more,
                semanticLabel: context.l10n.adhkarOptions,
                color: context.colors.iconBrand,
                onPressed: widget.onOptionsPressed,
              ),
            ),
            const AppGap(AppSpacing.s8),
            if (state is TasbeehLoading)
              AppSkeleton(
                child: Column(
                  children: [
                    TasbeehStatsCard(progress: progress),
                    const AppGap(AppSpacing.s8),
                    TasbeehPresetChips(onPresetSelected: (_) {}),
                  ],
                ),
              )
            else ...[
              if (progress.hasStatistics) ...[
                TasbeehStatsCard(progress: progress),
                const AppGap(AppSpacing.s8),
              ],
              if (selected == null)
                TasbeehPresetChips(
                  onPresetSelected: widget.onPresetSelected,
                  onCreatePressed: widget.onCreatePressed,
                )
              else
                TasbeehSavedCard(
                  item: selected,
                  onContinuePressed: widget.onContinuePressed,
                ),
            ],
          ],
        );
      },
    );
  }
}
