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
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_bar.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_button.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_screen_header.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/settings/adhkar_settings_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_items_nav.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_preset_chips.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_reminder_section.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_stats_row.dart';

/// Compact padding for the stats card in the tasbih header.
const EdgeInsetsGeometry _compactCardPadding = EdgeInsetsDirectional.symmetric(
  horizontal: AppSpacing.s4,
  vertical: AppSpacing.s4,
);

/// Tasbeeh screen (spec Part 2): the shared header, compact daily stats, the
/// focused reading card, and the shared counter bar with edit/delete. The
/// screen itself never scrolls; long text scrolls in the card. Like the
/// reader, it owns the volume-button interception lifetime while on screen
/// (spec Part 5).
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
  late final TasbeehReminderCubit _reminderCubit;
  late final Future<void> _reminderReady;
  late final AppLifecycleListener _lifecycleListener;
  bool _itemGoalDialogOpen = false;
  bool _startingItemRound = false;

  @override
  void initState() {
    super.initState();
    // Captured here rather than read in dispose: the element is already
    // deactivated by then, and looking up ancestors would throw.
    _cubit = context.read<TasbeehCubit>();
    _reminderCubit = context.read<TasbeehReminderCubit>();
    // Opens the settings, then auto-enables the reminder after permission is
    // granted (unless the user turned it off manually).
    _reminderReady = _prepareReminder();
    // The native bridge drops interception while backgrounded; restore it
    // when tasbeeh comes back to the foreground. A resume may also be the
    // first moment after midnight, so the day rolls over here too.
    _lifecycleListener = AppLifecycleListener(onResume: _onResume);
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

  void _onResume() {
    if (_cubit.isClosed) return;
    unawaited(_cubit.resyncVolumeInterception());
    unawaited(_cubit.refreshDay());
    if (!_reminderCubit.isClosed && mounted) {
      unawaited(_reminderCubit.onResume(tasbeehReminderContent(context)));
    }
  }

  Future<void> _prepareReminder() async {
    try {
      await _reminderCubit.load();
      if (!mounted || _reminderCubit.isClosed) return;
      await _reminderCubit.syncOnOpen(tasbeehReminderContent(context));
    } on Object {
      // The cubit surfaces its own failure state; opening the sheet retries.
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TasbeehCubit, TasbeehState>(
      listenWhen: (previous, current) =>
          previous is TasbeehLoaded &&
          current is TasbeehLoaded &&
          previous.itemGoalReachedSignal != current.itemGoalReachedSignal,
      listener: (context, state) {
        if (state is TasbeehLoaded) {
          unawaited(_showItemGoalDialog(context, state.goalReachedItemId));
        }
      },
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
                  AdhkarScreenHeader(
                    title: context.l10n.tasbeehTitle,
                    onBackPressed: () => context.popOrHome(),
                    onOptionsPressed: () => unawaited(_openMenu(context)),
                  ),
                  const AppGap(AppSpacing.s8),
                  Expanded(
                    child: switch (state) {
                      TasbeehLoading() => const _TasbeehSkeleton(),
                      TasbeehLoaded loaded => _buildLoaded(context, loaded),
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

  Widget _buildLoaded(BuildContext context, TasbeehLoaded state) {
    final selected = state.selected;
    final progress = state.progress;
    if (selected == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            padding: _compactCardPadding,
            child: TasbeehStatsRow(progress: progress),
          ),
          const AppGap(AppSpacing.s12),
          Text(
            context.l10n.tasbeehChooseZikr,
            style: AppTextStyles.font12W500Secondary(context),
          ),
          const AppGap(AppSpacing.s12),
          TasbeehPresetChips(
            onPresetSelected: (text) => unawaited(_addPreset(context, text)),
          ),
        ],
      );
    }
    var index = 0;
    for (var i = 0; i < state.items.length; i++) {
      if (state.items[i].id == selected.id) index = i;
    }
    return Column(
      children: [
        AppCard(
          padding: _compactCardPadding,
          child: TasbeehStatsRow(progress: progress),
        ),
        const AppGap(AppSpacing.s8),
        TasbeehItemsNav(
          currentIndex: index,
          total: state.items.length,
          onPrevious: () => _selectIndex(context, state, index - 1),
          onNext: () => _selectIndex(context, state, index + 1),
        ),
        const AppGap(AppSpacing.s8),
        Expanded(
          child: AdhkarReaderCard(
            text: selected.text,
            fontSize:
                AppSpacing.adhkarReadingFontSizes[state.settings.fontSizeStep],
          ),
        ),
        const AppGap(AppSpacing.s12),
        AdhkarCounterBar(
          count: selected.count,
          // Null target means free counting: the ring shows the actual
          // compact count and wraps at 1000.
          target: selected.targetCount,
          // A tap at the target starts the next cycle; free counting runs to
          // the cap, past the 1000 wrap.
          incrementEnabled: selected.hasTarget
              ? true
              : selected.count < AdhkarLimits.countCap,
          onIncrement: context.read<TasbeehCubit>().increment,
          onDecrement: context.read<TasbeehCubit>().decrement,
          onReset: context.read<TasbeehCubit>().reset,
          resetMessage: context.l10n.tasbeehResetCounterMessage,
          actions: [
            AdhkarCounterButton(
              key: const ValueKey('tasbeeh_edit'),
              icon: AppIcons.edit,
              label: context.l10n.edit,
              size: AppSpacing.icon20,
              onPressed: () => widget.onEditPressed(selected),
            ),
            AdhkarCounterButton(
              key: const ValueKey('tasbeeh_delete'),
              icon: AppIcons.delete,
              label: context.l10n.delete,
              size: AppSpacing.icon20,
              onPressed: () => widget.onDeletePressed(selected),
            ),
          ],
        ),
      ],
    );
  }

  void _selectIndex(BuildContext context, TasbeehLoaded state, int index) {
    if (index < 0 || index >= state.items.length) return;
    unawaited(_selectItem(context, state.items[index].id));
  }

  Future<void> _selectItem(BuildContext context, int id) async {
    final result = await context.read<TasbeehCubit>().select(id);
    if (result is FailureResult<void> && context.mounted) {
      AppToast.show(
        context,
        result.failure.message(context.l10n),
        type: AppToastType.error,
      );
    }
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

  Future<void> _openMenu(BuildContext context) async {
    final cubit = context.read<TasbeehCubit>();
    await cubit.pushVolumeCover();
    if (!context.mounted) {
      if (!cubit.isClosed) await cubit.popVolumeCover();
      return;
    }
    final action = await _showMenu(
      context,
      isEnabled: cubit.state is TasbeehLoaded,
    );
    if (!cubit.isClosed) await cubit.popVolumeCover();
    if (!context.mounted) return;
    switch (action) {
      case _TasbeehMenuAction.reminder:
        await _openTasbeehReminder(context);
      case _TasbeehMenuAction.settings:
        await _openSettings(context);
      case _TasbeehMenuAction.list:
        widget.onListPressed();
      case _TasbeehMenuAction.create:
        widget.onCreatePressed();
      case null:
        break;
    }
  }

  Future<_TasbeehMenuAction?> _showMenu(
    BuildContext context, {
    required bool isEnabled,
  }) {
    VoidCallback? action(_TasbeehMenuAction value) =>
        isEnabled ? () => context.pop(value) : null;
    return AppBottomSheet.show<_TasbeehMenuAction>(
      context,
      title: context.l10n.adhkarOptions,
      closeTooltip: context.l10n.adhkarBack,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MenuTile(
            key: const ValueKey('tasbeeh_menu_reminder'),
            icon: AppIcons.clock,
            label: context.l10n.reminderSheetTitle,
            onPressed: action(_TasbeehMenuAction.reminder),
          ),
          const AppDivider(),
          _MenuTile(
            key: const ValueKey('tasbeeh_menu_settings'),
            icon: AppIcons.settings,
            label: context.l10n.adhkarSettingsTitle,
            onPressed: action(_TasbeehMenuAction.settings),
          ),
          const AppDivider(),
          _MenuTile(
            key: const ValueKey('tasbeeh_menu_list'),
            icon: AppIcons.listCheck,
            label: context.l10n.tasbeehList,
            onPressed: action(_TasbeehMenuAction.list),
          ),
          const AppDivider(),
          _MenuTile(
            key: const ValueKey('tasbeeh_menu_create'),
            icon: AppIcons.add,
            label: context.l10n.tasbeehCreate,
            onPressed: action(_TasbeehMenuAction.create),
          ),
        ],
      ),
    );
  }

  Future<void> _openTasbeehReminder(BuildContext context) async {
    await _reminderReady;
    if (!context.mounted || _reminderCubit.isClosed) return;
    await _cubit.pushVolumeCover();
    try {
      await _reminderCubit.refreshPermissionFlags();
      if (!context.mounted) return;
      var state = _reminderCubit.state;
      if (state is TasbeehReminderReady && !state.permissionGranted) {
        await showTasbeehReminderPermissionSheet(context, _reminderCubit);
        if (!context.mounted) return;
        await _reminderCubit.refreshPermissionFlags();
        state = _reminderCubit.state;
        if (state is! TasbeehReminderReady || !state.permissionGranted) {
          return;
        }
      }
      if (!context.mounted) return;
      final saveEnabled = ValueNotifier<bool>(false);
      final sectionKey = GlobalKey<TasbeehReminderSectionState>();
      await AppBottomSheet.show<void>(
        context,
        title: context.l10n.tasbeehReminderLabel,
        closeTooltip: context.l10n.adhkarBack,
        saveText: context.l10n.save,
        saveEnabled: saveEnabled,
        onSave: () => unawaited(_saveReminder(context, sectionKey)),
        body: TasbeehReminderSection(
          key: sectionKey,
          cubit: _reminderCubit,
          saveEnabled: saveEnabled,
        ),
      );
    } finally {
      if (!_cubit.isClosed) await _cubit.popVolumeCover();
    }
  }

  Future<void> _saveReminder(
    BuildContext context,
    GlobalKey<TasbeehReminderSectionState> sectionKey,
  ) async {
    final section = sectionKey.currentState;
    if (section == null) return;
    final saved = await section.save();
    if (saved && context.mounted) context.pop();
  }

  Future<void> _openSettings(BuildContext context) async {
    final cubit = context.read<TasbeehCubit>();
    final state = cubit.state;
    if (state is! TasbeehLoaded) return;
    await cubit.pushVolumeCover();
    if (!context.mounted) {
      if (!cubit.isClosed) await cubit.popVolumeCover();
      return;
    }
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

  /// Shows the per-item congratulation once per target completion. Volume
  /// counting stays active while it is open, so the count can pass the goal.
  Future<void> _showItemGoalDialog(BuildContext context, int? itemId) async {
    if (_itemGoalDialogOpen || _cubit.isClosed || itemId == null) return;
    _itemGoalDialogOpen = true;
    final state = _cubit.state;
    var zikr = '';
    if (state is TasbeehLoaded) {
      for (final item in state.items) {
        if (item.id == itemId) zikr = item.text;
      }
    }
    var dialogOpen = true;
    final dialog = AppDialog.show(
      context,
      title: context.l10n.tasbeehItemGoalTitle,
      content: Text(
        context.l10n.tasbeehItemGoalMessage(zikr),
        style: AppTextStyles.font14W500Secondary(context),
      ),
      primaryLabel: context.l10n.tasbeehNewRound,
      onPrimaryPressed: () => unawaited(
        _startItemRound(context, itemId, isDialogOpen: () => dialogOpen),
      ),
      closeTooltip: context.l10n.close,
    );
    unawaited(dialog.whenComplete(() => dialogOpen = false));
    await dialog;
    _itemGoalDialogOpen = false;
  }

  Future<void> _startItemRound(
    BuildContext context,
    int itemId, {
    required bool Function() isDialogOpen,
  }) async {
    if (_startingItemRound || _cubit.isClosed) return;
    _startingItemRound = true;
    try {
      final result = await _cubit.startItemRound(itemId);
      if (result is FailureResult<void>) {
        if (context.mounted) {
          AppToast.show(
            context,
            result.failure.message(context.l10n),
            type: AppToastType.error,
          );
        }
        return;
      }
      // The header X may have closed the dialog while the write was in
      // flight; only pop when it is still the top route.
      if (isDialogOpen() && context.mounted) context.pop();
    } finally {
      _startingItemRound = false;
    }
  }
}

/// Actions offered by the tasbeeh options menu.
enum _TasbeehMenuAction { reminder, settings, list, create }

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return AppPressable(
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: AppSpacing.icon20,
              color: enabled
                  ? context.colors.iconBrand
                  : context.colors.iconDisabled,
            ),
            const AppGap.horizontal(AppSpacing.s12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.withOverrides(
                  AppTextStyles.font14W700Primary(context),
                  color: enabled ? null : context.colors.textDisabled,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TasbeehSkeleton extends StatelessWidget {
  const _TasbeehSkeleton();

  // Fake values for the loading bones only.
  static const int _bonesCount = 0;
  static const int _bonesTarget = 1;
  static const int _bonesNavIndex = 0;
  static const int _bonesItems = 3;
  static const TasbeehProgress _bonesProgress = TasbeehProgress(
    todayCount: 3,
    bestDayCount: 5,
    streakDays: 2,
  );

  @override
  Widget build(BuildContext context) {
    final sample = context.l10n.tasbeehChooseZikr;
    return AppSkeleton(
      child: Column(
        children: [
          AppCard(
            padding: _compactCardPadding,
            child: const TasbeehStatsRow(progress: _bonesProgress),
          ),
          const AppGap(AppSpacing.s8),
          TasbeehItemsNav(
            currentIndex: _bonesNavIndex,
            total: _bonesItems,
            onPrevious: () {},
            onNext: () {},
          ),
          const AppGap(AppSpacing.s8),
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
            resetMessage: context.l10n.tasbeehResetCounterMessage,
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
