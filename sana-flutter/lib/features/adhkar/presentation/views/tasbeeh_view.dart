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
/// scrolls; long text scrolls in the card. Like the reader, it owns the
/// volume-button interception lifetime while it is on screen (spec Part 5).
class TasbeehView extends StatefulWidget {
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
  State<TasbeehView> createState() => _TasbeehViewState();
}

class _TasbeehViewState extends State<TasbeehView> {
  late final TasbeehCubit _cubit;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    // Captured here rather than read in dispose: the element is already
    // deactivated by then, and looking up ancestors would throw.
    _cubit = context.read<TasbeehCubit>();
    // The native bridge drops interception while backgrounded; restore it
    // when tasbeeh comes back to the foreground.
    _lifecycleListener = AppLifecycleListener(
      onResume: _resyncVolumeInterception,
    );
    unawaited(_cubit.setVolumeInterceptionActive(true));
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    if (!_cubit.isClosed) {
      unawaited(_cubit.setVolumeInterceptionActive(false));
    }
    super.dispose();
  }

  void _resyncVolumeInterception() {
    if (!_cubit.isClosed) unawaited(_cubit.resyncVolumeInterception());
  }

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
                    _ActionsRow(
                      onListPressed: widget.onListPressed,
                      onCreatePressed: widget.onCreatePressed,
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
                                    onPresetSelected: (text) =>
                                        unawaited(_addPreset(context, text)),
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
                                    // Null target means free counting: the
                                    // ring shows the actual compact count and
                                    // wraps its progress at 1000.
                                    target: selected.targetCount,
                                    // A tap at the target starts the next
                                    // cycle; free counting runs to the cap,
                                    // past the 1000 gauge wrap.
                                    incrementEnabled: selected.hasTarget
                                        ? true
                                        : selected.count <
                                              AdhkarLimits.countCap,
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
                                        label: context.l10n.edit,
                                        size: AppSpacing.icon20,
                                        onPressed: () =>
                                            widget.onEditPressed(selected),
                                      ),
                                      AdhkarCounterButton(
                                        key: const ValueKey('tasbeeh_delete'),
                                        icon: AppIcons.delete,
                                        label: context.l10n.delete,
                                        size: AppSpacing.icon20,
                                        onPressed: () =>
                                            widget.onDeletePressed(selected),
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

  Future<void> _addPreset(BuildContext context, String text) async {
    final result = await context.read<TasbeehCubit>().addPreset(text);
    if (result is FailureResult<void> && context.mounted) {
      AppToast.show(
        context,
        result.failure.message(context.l10n),
        type: AppToastType.error,
      );
    }
  }

  Future<void> _openSettings(BuildContext context) async {
    final cubit = context.read<TasbeehCubit>();
    final state = cubit.state;
    if (state is! TasbeehLoaded) return;
    await cubit.pushVolumeCover();
    if (!context.mounted) return;
    await AppBottomSheet.show<void>(
      context,
      title: context.l10n.adhkarSettingsTitle,
      closeTooltip: context.l10n.adhkarBack,
      body: AdhkarSettingsSheet(
        settings: state.settings,
        onChanged: (settings) => _saveSettings(context, cubit, settings),
      ),
    );
    if (!cubit.isClosed) await cubit.popVolumeCover();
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

class _ActionsRow extends StatelessWidget {
  const _ActionsRow({
    required this.onListPressed,
    required this.onCreatePressed,
  });

  final VoidCallback onListPressed;
  final VoidCallback onCreatePressed;

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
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
          _ActionsRow(onListPressed: () {}, onCreatePressed: () {}),
          const AppGap(AppSpacing.s12),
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
            actions: [
              AdhkarCounterButton(
                key: const ValueKey('tasbeeh_edit'),
                icon: AppIcons.edit,
                label: context.l10n.edit,
                size: AppSpacing.icon20,
                onPressed: () {},
              ),
              AdhkarCounterButton(
                key: const ValueKey('tasbeeh_delete'),
                icon: AppIcons.delete,
                label: context.l10n.delete,
                size: AppSpacing.icon20,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
