import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_button.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_button.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_tap.dart';
import 'package:sana/features/adhkar/presentation/widgets/settings/adhkar_settings_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_initial_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_reading_card.dart';

/// Tasbeeh screen (spec Part 2): the focused card with the counter, the pill
/// with decrement/reset, list and create actions, and the shared reading
/// settings. The screen itself never scrolls; long text scrolls in the card.
class TasbeehView extends StatelessWidget {
  const TasbeehView({
    required this.onListPressed,
    required this.onCreatePressed,
    required this.onEditPressed,
    required this.onDeletePressed,
    super.key,
  });

  final VoidCallback onListPressed;
  final VoidCallback onCreatePressed;
  final ValueChanged<TasbeehItem> onEditPressed;
  final ValueChanged<TasbeehItem> onDeletePressed;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TasbeehCubit, TasbeehState>(
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: context.screenPaddingX,
                end: context.screenPaddingX,
                bottom: context.screenBottom,
              ),
              child: Column(
                children: [
                  _Header(
                    onSettingsPressed: () => unawaited(_openSettings(context)),
                  ),
                  const AppGap(AppSpacing.s8),
                  Row(
                    children: [
                      AppButton(
                        key: const ValueKey('tasbeeh_list_action'),
                        label: context.l10n.tasbeehList,
                        variant: AppButtonVariant.text,
                        onPressed: onListPressed,
                      ),
                      const Spacer(),
                      AppButton(
                        key: const ValueKey('tasbeeh_create_action'),
                        label: context.l10n.tasbeehCreate,
                        variant: AppButtonVariant.text,
                        onPressed: onCreatePressed,
                      ),
                    ],
                  ),
                  const AppGap(AppSpacing.s12),
                  Expanded(
                    child: switch (state) {
                      TasbeehLoading() => _TasbeehSkeleton(
                        settings: const ReadingSettings.defaults(),
                      ),
                      TasbeehLoaded(:final selected, :final settings) =>
                        selected == null
                            ? Align(
                                alignment: AlignmentDirectional.topCenter,
                                child: TasbeehInitialCard(
                                  onPresetSelected: (text) => context
                                      .read<TasbeehCubit>()
                                      .addPreset(text),
                                  onCreatePressed: onCreatePressed,
                                ),
                              )
                            : Column(
                                children: [
                                  Expanded(
                                    child: TasbeehReadingCard(
                                      item: selected,
                                      fontSize:
                                          AppSpacing
                                              .adhkarReadingFontSizes[settings
                                              .fontSizeStep],
                                      onEditPressed: () =>
                                          onEditPressed(selected),
                                      onDeletePressed: () =>
                                          onDeletePressed(selected),
                                    ),
                                  ),
                                  const AppGap(AppSpacing.s12),
                                  _CountingBar(
                                    count: selected.count,
                                    target:
                                        selected.targetCount ??
                                        AdhkarLimits.tasbeehGaugeWrap,
                                    onIncrement: context
                                        .read<TasbeehCubit>()
                                        .increment,
                                    onDecrement: context
                                        .read<TasbeehCubit>()
                                        .decrement,
                                    onReset: context.read<TasbeehCubit>().reset,
                                  ),
                                ],
                              ),
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openSettings(BuildContext context) async {
    final cubit = context.read<TasbeehCubit>();
    final state = cubit.state;
    if (state is! TasbeehLoaded) return;
    await AppBottomSheet.show<void>(
      context,
      title: context.l10n.adhkarSettingsTitle,
      closeTooltip: context.l10n.adhkarBack,
      body: AdhkarSettingsSheet(
        settings: state.settings,
        onChanged: (settings) => _saveSettings(context, cubit, settings),
      ),
    );
  }

  Future<bool> _saveSettings(
    BuildContext context,
    TasbeehCubit cubit,
    ReadingSettings settings,
  ) async {
    final result = await cubit.updateSettings(settings);
    if (result is FailureResult<void>) {
      if (context.mounted) {
        AppToast.show(
          context,
          result.failure.message(context.l10n),
          type: AppToastType.error,
        );
      }
      return false;
    }
    return true;
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onSettingsPressed});

  final VoidCallback onSettingsPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIconButton(
          icon: AppIcons.back,
          tooltip: context.l10n.adhkarBack,
          alignment: AlignmentDirectional.centerStart,
          onPressed: () => context.pop(),
        ),
        Expanded(
          child: Text(
            context.l10n.tasbeehTitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font16W700Primary(context),
          ),
        ),
        AppIconButton(
          icon: AppIcons.more,
          tooltip: context.l10n.adhkarOptions,
          color: context.colors.iconBrand,
          alignment: AlignmentDirectional.centerEnd,
          onPressed: onSettingsPressed,
        ),
      ],
    );
  }
}

class _CountingBar extends StatelessWidget {
  const _CountingBar({
    required this.count,
    required this.target,
    required this.onIncrement,
    required this.onDecrement,
    required this.onReset,
  });

  final int count;
  final int target;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final canAdjust = count > 0;
    final canIncrement = count < target;
    return Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.adhkarCounterHint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ),
        const AppGap.horizontal(AppSpacing.s8),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s8,
            vertical: AppSpacing.s4,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.r24),
            border: Border.all(
              width: AppSpacing.bw1,
              color: context.colors.dividerColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AdhkarCounterTap(
                key: const ValueKey('tasbeeh_counter_tap'),
                count: count,
                target: target,
                dimension: AppSpacing.icon56,
                onPressed: canIncrement ? onIncrement : null,
              ),
              AdhkarCounterButton(
                key: const ValueKey('tasbeeh_decrement'),
                icon: AppIcons.minus,
                label: context.l10n.adhkarDecrementOne,
                onPressed: canAdjust ? onDecrement : null,
              ),
              AdhkarCounterButton(
                key: const ValueKey('tasbeeh_reset'),
                icon: AppIcons.refresh,
                label: context.l10n.adhkarResetCounter,
                onPressed: canAdjust ? onReset : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TasbeehSkeleton extends StatelessWidget {
  const _TasbeehSkeleton({required this.settings});

  final ReadingSettings settings;

  @override
  Widget build(BuildContext context) {
    final sample = context.l10n.tasbeehChooseZikr;
    return AppSkeleton(
      child: Column(
        children: [
          Expanded(
            child: TasbeehReadingCard(
              item: TasbeehItem(id: 0, text: sample),
              fontSize:
                  AppSpacing.adhkarReadingFontSizes[settings.fontSizeStep],
              onEditPressed: () {},
              onDeletePressed: () {},
            ),
          ),
          const AppGap(AppSpacing.s12),
          _CountingBar(
            count: 0,
            target: 1,
            onIncrement: () {},
            onDecrement: () {},
            onReset: () {},
          ),
        ],
      ),
    );
  }
}
