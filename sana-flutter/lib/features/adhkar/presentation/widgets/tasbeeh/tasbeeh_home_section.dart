import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_preset_chips.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_saved_card.dart';

/// Tasbeeh section for the main home (spec Part 2): the section header with
/// the create action, then the presets or the saved gauge card - always
/// directly on the screen, never wrapped in an outer card.
class TasbeehHomeSection extends StatefulWidget {
  const TasbeehHomeSection({
    required this.onPresetSelected,
    required this.onCreatePressed,
    required this.onContinuePressed,
    super.key,
  });

  final ValueChanged<String> onPresetSelected;
  final VoidCallback onCreatePressed;
  final VoidCallback onContinuePressed;

  @override
  State<TasbeehHomeSection> createState() => _TasbeehHomeSectionState();
}

class _TasbeehHomeSectionState extends State<TasbeehHomeSection> {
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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSectionHeader(
              title: context.l10n.tasbeehTitle,
              trailingMaxWidth: null,
              trailing: AppPressable(
                onPressed: widget.onCreatePressed,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      AppIcons.add,
                      size: AppSpacing.icon16,
                      color: context.colors.iconBrand,
                    ),
                    const AppGap.horizontal(AppSpacing.s4),
                    Text(
                      context.l10n.tasbeehCreate,
                      style: AppTextStyles.font12W700Brand(context),
                    ),
                  ],
                ),
              ),
            ),
            const AppGap(AppSpacing.s8),
            if (state is TasbeehLoading)
              AppSkeleton(
                child: Column(
                  children: [
                    Text(
                      context.l10n.tasbeehChooseZikr,
                      style: AppTextStyles.font12W500Secondary(context),
                    ),
                    const AppGap(AppSpacing.s12),
                    TasbeehPresetChips(onPresetSelected: (_) {}),
                  ],
                ),
              )
            else if (selected == null) ...[
              Text(
                context.l10n.tasbeehChooseZikr,
                style: AppTextStyles.font12W500Secondary(context),
              ),
              const AppGap(AppSpacing.s12),
              TasbeehPresetChips(onPresetSelected: widget.onPresetSelected),
            ] else
              TasbeehSavedCard(
                item: selected,
                progress: (state as TasbeehLoaded).progress,
                onContinuePressed: widget.onContinuePressed,
              ),
          ],
        );
      },
    );
  }
}
