import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/core/widgets/app_delayed_skeleton.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_top_bar.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';
import 'package:sana/features/adhkar/presentation/adhkar_navigation.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/utils/dhikr_preview.dart';
import 'package:sana/features/adhkar/presentation/utils/reading_font_sizes.dart';
import 'package:sana/features/adhkar/presentation/widgets/settings/adhkar_settings_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_bead_string.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_focused_header.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_item_actions_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_preset_chips.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_reminder_section.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_stats_capsule.dart';

/// Living Tasbeeh screen: compact daily stats, a focused scrollable dhikr
/// header flanked by previous/next navigation arrows, and a tactile
/// interactive curved prayer-bead loop where dragging/pulling forward counts
/// up and pulling backward counts down (no `+`/`-` buttons). Like the reader,

/// it owns the volume-button interception lifetime while on screen.
class TasbeehView extends StatefulWidget {
  const TasbeehView({super.key});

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
    _cubit = context.read<TasbeehCubit>();
    _reminderCubit = context.read<TasbeehReminderCubit>();
    _reminderReady = _prepareReminder();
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
          appBar: AppTopBar(
            title: context.l10n.tasbeehTitle,
            backTooltip: context.l10n.back,
            onBackPressed: () => context.popOrHome(),
            trailing: AppIconButton(
              icon: AppIcons.settings,
              tooltip: context.l10n.adhkarSettingsTitle,
              color: context.colors.iconBrand,
              alignment: AlignmentDirectional.centerEnd,
              onPressed: () => unawaited(_openSettings(context)),
            ),
          ),
          body: switch (state) {
            TasbeehLoading() => const AppDelayedSkeleton(
              loading: true,
              skeleton: _TasbeehSkeleton(),
              child: SizedBox.shrink(),
            ),
            TasbeehLoaded loaded => _buildContent(context, loaded),
          },
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, TasbeehLoaded state) {
    final fontSize = ReadingFontSizes.scale[state.settings.fontSizeStep];
    final horizontalPadding = context.screenPaddingX;

    if (state.items.isEmpty) {
      return SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(
          horizontalPadding,
          AppSpacing.s8,
          horizontalPadding,
          context.screenBottom,
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                AppIconButton(
                  icon: AppIcons.clock,
                  tooltip: context.l10n.reminderSheetTitle,
                  color: context.colors.iconBrand,
                  onPressed: () => unawaited(_openTasbeehReminder(context)),
                ),
                Flexible(child: TasbeehStatsCapsule(progress: state.progress)),
                AppIconButton(
                  icon: AppIcons.listAdd,
                  tooltip: context.l10n.tasbeehList,
                  color: context.colors.iconBrand,
                  onPressed: () => unawaited(showTasbeehItems(context, _cubit)),
                ),
              ],
            ),
            const AppGap(AppSpacing.s16),
            TasbeehPresetChips(
              onPresetSelected: (text) => unawaited(_addPreset(context, text)),
              onCreatePressed: () =>
                  unawaited(showTasbeehForm(context, _cubit)),
            ),
          ],
        ),
      );
    }

    final currentItem = state.selected ?? state.items.first;
    final currentIndex = state.items.indexWhere(
      (element) => element.id == currentItem.id,
    );
    final safeIndex = currentIndex < 0 ? 0 : currentIndex;
    final hasPrev = safeIndex > 0;
    final hasNext = safeIndex < state.items.length - 1;

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        horizontalPadding,
        AppSpacing.s8,
        horizontalPadding,
        context.screenBottom,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxTextHeight = constraints.maxHeight * AppConstants.half50;
          return Stack(
            children: [
              // Layer 1: Living sebha anchored cleanly at the bottom at full
              // size â€” never shrunk or pushed off when text is long.
              Positioned.fill(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    heightFactor: AppConstants.ratio72,
                    widthFactor: AppConstants.one,
                    child: TasbeehBeadString(
                      key: ValueKey('tasbeeh_bead_string_${currentItem.id}'),
                      interactiveKey: ValueKey(
                        'tasbeeh_count_area_${currentItem.id}',
                      ),
                      doneBadgeKey: const ValueKey('adhkar_counter_done'),
                      count: currentItem.count,
                      targetCount: currentItem.targetCount,
                      onIncrement: () => _cubit.incrementAt(currentItem.id),
                      onDecrement: () => _cubit.decrementAt(currentItem.id),
                    ),
                  ),
                ),
              ),
              // Layer 2: Floating stats capsule + natural-height dhikr header.
              // Long text flows naturally over the upper space of the sebha
              // and only scrolls if it exceeds half the screen height.
              Align(
                alignment: Alignment.topCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        AppIconButton(
                          icon: AppIcons.clock,
                          tooltip: context.l10n.reminderSheetTitle,
                          color: context.colors.iconBrand,
                          onPressed: () =>
                              unawaited(_openTasbeehReminder(context)),
                        ),
                        Flexible(
                          child: TasbeehStatsCapsule(progress: state.progress),
                        ),
                        AppIconButton(
                          icon: AppIcons.listAdd,
                          tooltip: context.l10n.tasbeehList,
                          color: context.colors.iconBrand,
                          onPressed: () =>
                              unawaited(showTasbeehItems(context, _cubit)),
                        ),
                      ],
                    ),
                    const AppGap(AppSpacing.s16),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: maxTextHeight),
                      child: TasbeehFocusedHeader(
                        item: currentItem,
                        total: state.items.length,
                        fontSize: fontSize,
                        onTextPressed: () =>
                            unawaited(_openItemActions(context, currentItem)),
                        onPreviousPressed: hasPrev
                            ? () => unawaited(
                                _cubit.select(state.items[safeIndex - 1].id),
                              )
                            : null,
                        onNextPressed: hasNext
                            ? () => unawaited(
                                _cubit.select(state.items[safeIndex + 1].id),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openItemActions(BuildContext context, TasbeehItem item) async {
    TasbeehItemAction? action;
    await _cubit.withVolumeCovered(() async {
      action = await TasbeehItemActionsSheet.show(context, itemText: item.text);
    });
    if (!context.mounted) return;
    switch (action) {
      case TasbeehItemAction.edit:
        await showTasbeehForm(context, _cubit, item: item);
      case TasbeehItemAction.delete:
        await confirmDeleteTasbeeh(context, _cubit, item);
      case null:
        break;
    }
  }

  Future<void> _addPreset(BuildContext context, String text) async {
    final result = await context.read<TasbeehCubit>().addPreset(text);
    if (result is FailureResult<void> && context.mounted) {
      AppToast.showError(context, result.failure);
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
      if (isDialogOpen() && context.mounted) context.pop();
    } finally {
      _startingItemRound = false;
    }
  }
}

class _TasbeehSkeleton extends StatelessWidget {
  const _TasbeehSkeleton();

  static const TasbeehProgress _bonesProgress = TasbeehProgress(
    todayCount: 3,
    bestDayCount: 5,
    streakDays: 2,
  );

  static const TasbeehItem _fakeItem = TasbeehItem(
    id: 0,
    text: '........ ........ ........',
    count: 0,
    targetCount: 33,
  );

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = context.screenPaddingX;
    return AppSkeleton(
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          horizontalPadding,
          AppSpacing.s8,
          horizontalPadding,
          context.screenBottom,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxTextHeight = constraints.maxHeight * AppConstants.half50;
            return Stack(
              children: [
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      heightFactor: AppConstants.ratio72,
                      widthFactor: AppConstants.one,
                      child: TasbeehBeadString(
                        count: _fakeItem.count,
                        targetCount: _fakeItem.targetCount,
                        onIncrement: () {},
                        onDecrement: () {},
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Skeleton.keep(
                            child: AppIconButton(
                              icon: AppIcons.clock,
                              tooltip: context.l10n.reminderSheetTitle,
                              color: context.colors.iconBrand,
                              onPressed: () {},
                            ),
                          ),
                          const Flexible(
                            child: TasbeehStatsCapsule(progress: _bonesProgress),
                          ),
                          Skeleton.keep(
                            child: AppIconButton(
                              icon: AppIcons.listAdd,
                              tooltip: context.l10n.tasbeehList,
                              color: context.colors.iconBrand,
                              onPressed: () {},
                            ),
                          ),
                        ],
                      ),
                      const AppGap(AppSpacing.s16),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: maxTextHeight),
                        child: TasbeehFocusedHeader(
                          item: _fakeItem,
                          total: 1,
                          fontSize: AppSpacing.f32,
                          onTextPressed: () {},
                          onPreviousPressed: null,
                          onNextPressed: null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}