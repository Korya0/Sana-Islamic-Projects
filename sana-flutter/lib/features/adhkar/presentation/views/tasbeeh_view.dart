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
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_bar.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_button.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_screen_header.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/settings/adhkar_settings_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_preset_chips.dart';

/// Tasbeeh screen (spec Part 2): the shared header, the focused reading card,
/// and the shared counter bar with edit/delete. The screen itself never
/// scrolls; long text scrolls in the card.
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
        final selected = state is TasbeehLoaded ? state.selected : null;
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
                  AdhkarScreenHeader(
                    title: context.l10n.tasbeehTitle,
                    onBackPressed: () => context.pop(),
                    onOptionsPressed: () => unawaited(_openSettings(context)),
                  ),
                  const AppGap(AppSpacing.s8),
                  // The initial card already offers create, so the screen's
                  // own actions only appear once an item is shown.
                  if (selected != null)
                    Row(
                      children: [
                        _TextAction(
                          key: const ValueKey('tasbeeh_list_action'),
                          icon: AppIcons.listCheck,
                          label: context.l10n.tasbeehList,
                          onPressed: onListPressed,
                        ),
                        const Spacer(),
                        _TextAction(
                          key: const ValueKey('tasbeeh_create_action'),
                          icon: AppIcons.add,
                          label: context.l10n.tasbeehCreate,
                          onPressed: onCreatePressed,
                        ),
                      ],
                    ),
                  const AppGap(AppSpacing.s12),
                  Expanded(
                    child: switch (state) {
                      TasbeehLoading() => const _TasbeehSkeleton(),
                      TasbeehLoaded(:final selected, :final settings) =>
                        selected == null
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    context.l10n.tasbeehChooseZikr,
                                    style: AppTextStyles.font12W500Secondary(
                                      context,
                                    ),
                                  ),
                                  const AppGap(AppSpacing.s12),
                                  TasbeehPresetChips(
                                    onPresetSelected: (text) => context
                                        .read<TasbeehCubit>()
                                        .addPreset(text),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  Expanded(
                                    child: AdhkarReaderCard(
                                      text: selected.text,
                                      fontSize:
                                          AppSpacing
                                              .adhkarReadingFontSizes[settings
                                              .fontSizeStep],
                                    ),
                                  ),
                                  const AppGap(AppSpacing.s12),
                                  AdhkarCounterBar(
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
                                    actions: [
                                      AdhkarCounterButton(
                                        key: const ValueKey('tasbeeh_edit'),
                                        icon: AppIcons.edit,
                                        label: context.l10n.tasbeehEdit,
                                        size: AppSpacing.icon20,
                                        onPressed: () =>
                                            onEditPressed(selected),
                                      ),
                                      AdhkarCounterButton(
                                        key: const ValueKey('tasbeeh_delete'),
                                        icon: AppIcons.delete,
                                        label: context.l10n.tasbeehDelete,
                                        size: AppSpacing.icon20,
                                        onPressed: () =>
                                            onDeletePressed(selected),
                                      ),
                                    ],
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

class _TextAction extends StatelessWidget {
  const _TextAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSpacing.icon16, color: context.colors.iconBrand),
          const AppGap.horizontal(AppSpacing.s4),
          Text(label, style: AppTextStyles.font12W700Brand(context)),
        ],
      ),
    );
  }
}

class _TasbeehSkeleton extends StatelessWidget {
  const _TasbeehSkeleton();

  // Fake values for the loading bones only.
  static const int _bonesCount = 0;
  static const int _bonesTarget = 1;

  @override
  Widget build(BuildContext context) {
    final sample = context.l10n.tasbeehChooseZikr;
    return AppSkeleton(
      child: Column(
        children: [
          Expanded(
            child: AdhkarReaderCard(text: sample, fontSize: AppSpacing.f24),
          ),
          const AppGap(AppSpacing.s12),
          AdhkarCounterBar(
            count: _bonesCount,
            target: _bonesTarget,
            onIncrement: () {},
            onDecrement: () {},
            onReset: () {},
          ),
        ],
      ),
    );
  }
}
