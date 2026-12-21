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
import 'package:sana/core/widgets/app_header.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/utils/dhikr_preview.dart';
import 'package:sana/features/adhkar/presentation/utils/reading_font_sizes.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_bar.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/settings/adhkar_settings_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_item_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_options_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_preset_chips.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_reminder_section.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_stats_row.dart';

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
          body: Column(
            children: [
              AppTopBar(
                title: context.l10n.tasbeehTitle,
                backTooltip: context.l10n.adhkarBack,
                onBackPressed: () => context.popOrHome(),
                trailing: AppIconButton(
                  icon: AppIcons.more,
                  tooltip: context.l10n.adhkarOptions,
                  color: context.colors.iconBrand,
                  alignment: AlignmentDirectional.centerEnd,
                  onPressed: () => unawaited(_openMenu(context)),
                ),
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        context.screenPaddingX,
                        AppSpacing.s8,
                        context.screenPaddingX,
                        context.screenBottom,
                      ),
                      sliver: switch (state) {
                        TasbeehLoading() => const SliverToBoxAdapter(
                          child: _TasbeehSkeleton(),
                        ),
                        TasbeehLoaded loaded => _buildLoaded(context, loaded),
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoaded(BuildContext context, TasbeehLoaded state) {
    final cubit = context.read<TasbeehCubit>();
    final fontSize = ReadingFontSizes.scale[state.settings.fontSizeStep];
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: TasbeehStatsCard(progress: state.progress)),
        const SliverToBoxAdapter(child: AppGap(AppSpacing.s12)),
        if (state.items.isEmpty)
          SliverToBoxAdapter(
            child: TasbeehPresetChips(
              onPresetSelected: (text) => unawaited(_addPreset(context, text)),
            ),
          )
        else
          SliverList.separated(
            itemCount: state.items.length,
            separatorBuilder: (_, _) => const AppGap(AppSpacing.s12),
            itemBuilder: (context, index) {
              final item = state.items[index];
              return TasbeehItemCard(
                key: ValueKey('tasbeeh_item_${item.id}'),
                item: item,
                fontSize: fontSize,
                onIncrement: () => cubit.incrementAt(item.id),
                onDecrement: () => cubit.decrementAt(item.id),
                onReset: () => cubit.resetAt(item.id),
                onEdit: () => widget.onEditPressed(item),
                onDelete: () => widget.onDeletePressed(item),
              );
            },
          ),
      ],
    );
  }

  Future<void> _addPreset(BuildContext context, String text) async {
    final result = await context.read<TasbeehCubit>().addPreset(text);
    if (result is FailureResult<void> && context.mounted) {
      AppToast.showError(context, result.failure);
    }
  }

  Future<void> _openMenu(BuildContext context) async {
    final cubit = context.read<TasbeehCubit>();
    TasbeehOptionsAction? action;
    await cubit.withVolumeCovered(() async {
      action = await TasbeehOptionsSheet.show(
        context,
        isEnabled: cubit.state is TasbeehLoaded,
      );
    });
    if (!context.mounted) return;
    switch (action) {
      case TasbeehOptionsAction.reminder:
        await _openTasbeehReminder(context);
      case TasbeehOptionsAction.settings:
        await _openSettings(context);
      case TasbeehOptionsAction.list:
        widget.onListPressed();
      case TasbeehOptionsAction.create:
        widget.onCreatePressed();
      case null:
        break;
    }
  }

  Future<void> _openTasbeehReminder(BuildContext context) async {
    await _reminderReady;
    if (!context.mounted || _reminderCubit.isClosed) return;
    await _cubit.withVolumeCovered(
      () => showTasbeehReminderSheet(context, _reminderCubit),
    );
  }

  Future<void> _openSettings(BuildContext context) async {
    final cubit = context.read<TasbeehCubit>();
    final state = cubit.state;
    if (state is! TasbeehLoaded) return;
    await cubit.withVolumeCovered(
      () => AdhkarSettingsSheet.show(
        context,
        settings: state.settings,
        onSave: cubit.updateSettings,
      ),
    );
  }

  /// Shows the per-item congratulation once per target completion. Volume
  /// counting stays active while it is open, so the count can pass the goal.
  Future<void> _showItemGoalDialog(BuildContext context, int? itemId) async {
    if (_itemGoalDialogOpen || _cubit.isClosed || itemId == null) return;
    _itemGoalDialogOpen = true;
    final state = _cubit.state;
    final zikr = state is TasbeehLoaded
        ? state.items.itemById(itemId)?.text ?? ''
        : '';
    var dialogOpen = true;
    final dialog = AppDialog.show(
      context,
      title: context.l10n.tasbeehItemGoalTitle,
      content: Text(
        context.l10n.tasbeehItemGoalMessage(dhikrPreview(zikr)),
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
        if (context.mounted) AppToast.showError(context, result.failure);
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

class _TasbeehSkeleton extends StatelessWidget {
  const _TasbeehSkeleton();

  // Fake values for the loading bones only.
  static const int _bonesCount = 0;
  static const int _bonesTarget = 1;
  static const int _bonesItems = 2;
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
          const TasbeehStatsCard(progress: _bonesProgress),
          const AppGap(AppSpacing.s12),
          for (var index = 0; index < _bonesItems; index++) ...[
            if (index > 0) const AppGap(AppSpacing.s12),
            AdhkarReaderCard(
              text: sample,
              fontSize: AppSpacing.f24,
              footer: AdhkarCounterBar(
                count: _bonesCount,
                target: _bonesTarget,
                onIncrement: () {},
                onDecrement: () {},
                onReset: () {},
                resetMessage: context.l10n.tasbeehResetCounterMessage,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
