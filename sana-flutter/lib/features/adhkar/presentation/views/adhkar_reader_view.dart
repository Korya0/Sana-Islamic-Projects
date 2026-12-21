import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/clipboard_copy.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_header.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_state.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_copy_text.dart';
import 'package:sana/features/adhkar/presentation/utils/reading_font_sizes.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_menu_tile.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_skeleton.dart';
import 'package:sana/features/adhkar/presentation/widgets/settings/adhkar_settings_sheet.dart';

/// Reading screen (spec Part 1): one scrolling list of every zikr card, each
/// with its own counter and actions. It handles every state, the shared
/// settings sheet, the exit confirmation, and the completion dialog.
class AdhkarReaderView extends StatefulWidget {
  const AdhkarReaderView({
    required this.categoryKey,
    required this.onEditPressed,
    this.onReminderPressed,
    this.onCategoryDeleted,
    super.key,
  });

  final String categoryKey;

  /// Opens the category editor for this category; the owner refreshes the
  /// session when the editor returns (spec Part 3).
  final Future<void> Function() onEditPressed;

  /// Opens the reminder sheet for this category (spec Part 4).
  final Future<void> Function()? onReminderPressed;

  /// Cleans the category's reminders after a successful delete.
  final Future<void> Function()? onCategoryDeleted;

  @override
  State<AdhkarReaderView> createState() => _AdhkarReaderViewState();
}

class _AdhkarReaderViewState extends State<AdhkarReaderView> {
  late final AppLifecycleListener _lifecycleListener;
  final ScrollController _scrollController = ScrollController();

  /// Fraction of a viewport walked per attempt while revealing a far card.
  static const double _revealStep = 0.8;

  /// One key per item id, so the list can scroll to a card even after a
  /// reorder or an edit.
  final Map<int, GlobalKey> _itemKeys = {};

  bool _completionDialogOpen = false;
  int _lastCompletionSignal = 0;
  int _lastFocusSignal = 0;

  @override
  void initState() {
    super.initState();
    // The native bridge drops interception while backgrounded; restore it
    // when the reader comes back to the foreground.
    _lifecycleListener = AppLifecycleListener(
      onResume: _resyncVolumeInterception,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _lifecycleListener.dispose();
    super.dispose();
  }

  void _resyncVolumeInterception() {
    final cubit = context.read<ReaderCubit>();
    if (!cubit.isClosed) unawaited(cubit.resyncVolumeInterception());
  }

  /// Offers an exit after the whole session is complete, but never closes the
  /// reader by itself: the header X or a tap outside dismisses the dialog and
  /// counting can continue freely.
  Future<void> _showCompletionDialog(BuildContext context) async {
    if (_completionDialogOpen) return;
    _completionDialogOpen = true;
    final shouldExit = await AppDialog.show(
      context,
      title: context.l10n.adhkarCompleted,
      content: Text(
        context.l10n.adhkarCompletedMessage,
        style: AppTextStyles.font14W500Secondary(context),
      ),
      primaryLabel: context.l10n.adhkarExitConfirm,
      onPrimaryPressed: () =>
          Navigator.of(context, rootNavigator: true).pop(true),
      closeTooltip: context.l10n.close,
    );
    _completionDialogOpen = false;
    if (shouldExit == true && context.mounted) context.popOrHome();
  }

  /// Reacts to the session signals: the completion dialog once, and one
  /// scroll to the focused card.
  void _onSessionChanged(BuildContext context, ReaderLoaded state) {
    if (state.completionSignal != _lastCompletionSignal) {
      _lastCompletionSignal = state.completionSignal;
      unawaited(_showCompletionDialog(context));
    }
    if (state.focusSignal != _lastFocusSignal) {
      _lastFocusSignal = state.focusSignal;
      unawaited(_focusItem(state, state.currentIndex));
    }
  }

  /// Scrolls to the item at [index] so the user sees the list move: an
  /// animated proportional guess first (the sliver builds lazily), then
  /// `ensureVisible` once the card exists, walking toward it when the guess
  /// was still too short.
  Future<void> _focusItem(ReaderLoaded state, int index) async {
    if (index < 0 || index >= state.items.length) return;
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final estimate = state.items.length <= 1
        ? 0.0
        : index / (state.items.length - 1) * position.maxScrollExtent;
    final target = estimate.clamp(0.0, position.maxScrollExtent);
    if ((target - position.pixels).abs() > 1) {
      await _scrollController.animateTo(
        target,
        duration: AppDurations.ms400,
        curve: AppCurves.easeOutCubic,
      );
      if (!mounted) return;
    }
    await _reveal(state, index, state.items[index].id, attempt: 0);
  }

  Future<void> _reveal(
    ReaderLoaded state,
    int index,
    int id, {
    required int attempt,
  }) async {
    final itemContext = _itemKeys[id]?.currentContext;
    if (itemContext != null) {
      await Scrollable.ensureVisible(
        itemContext,
        alignment: 0.1,
        duration: AppDurations.ms500,
        curve: AppCurves.easeOutCubic,
      );
      return;
    }
    if (attempt >= 3 || !_scrollController.hasClients) return;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_scrollController.hasClients) return;
    final current = _scrollController.position;
    // No built card tells us the side: all built ones below the target
    // means it is further down (and the reverse).
    var below = true;
    for (var i = 0; i < state.items.length; i++) {
      if (_itemKeys[state.items[i].id]?.currentContext == null) continue;
      if (i > index) {
        below = false;
        break;
      }
    }
    final target =
        (current.pixels +
                current.viewportDimension * _revealStep * (below ? 1 : -1))
            .clamp(0.0, current.maxScrollExtent);
    await _scrollController.animateTo(
      target,
      duration: AppDurations.ms200,
      curve: AppCurves.easeOutCubic,
    );
    if (!mounted) return;
    await _reveal(state, index, id, attempt: attempt + 1);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReaderCubit, ReaderState>(
      listenWhen: (previous, current) =>
          previous is ReaderLoaded &&
          current is ReaderLoaded &&
          (current.completionSignal > previous.completionSignal ||
              current.focusSignal > previous.focusSignal),
      listener: (context, state) {
        if (state is ReaderLoaded) _onSessionChanged(context, state);
      },
      builder: (context, state) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          unawaited(_handleExit(context));
        },
        child: Scaffold(
          body: Column(
            children: [
              AppTopBar(
                title: state is ReaderLoaded ? state.categoryTitle : '',
                backTooltip: context.l10n.adhkarBack,
                onBackPressed: () => unawaited(_handleExit(context)),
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
                  controller: _scrollController,
                  slivers: _body(context, state),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context, ReaderState state) {
    switch (state) {
      case ReaderInitial() || ReaderLoading():
        return const [SliverToBoxAdapter(child: AdhkarReaderSkeleton())];
      case ReaderFailed(:final failure):
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppStateContent.error(
              context,
              message: failure.message(context.l10n),
              onRetry: () =>
                  context.read<ReaderCubit>().load(widget.categoryKey),
            ),
          ),
        ];
      case ReaderLoaded():
        if (state.items.isEmpty) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: AppStateContent(
                  icon: AppIcons.empty,
                  title: context.l10n.adhkarEmptyItems,
                  buttonLabel: context.l10n.adhkarBack,
                  onPressed: () => context.pop(),
                  variant: AppStateVariant.inline,
                ),
              ),
            ),
          ];
        }
        final cubit = context.read<ReaderCubit>();
        final fontSize = ReadingFontSizes.scale[state.settings.fontSizeStep];
        return [
          SliverPadding(
            padding: EdgeInsetsDirectional.fromSTEB(
              context.screenPaddingX,
              AppSpacing.s12,
              context.screenPaddingX,
              context.screenBottom,
            ),
            sliver: SliverList.separated(
              itemCount: state.items.length,
              separatorBuilder: (_, _) => const AppGap(AppSpacing.s12),
              itemBuilder: (context, index) {
                final item = state.items[index];
                return AdhkarReaderItem(
                  key: _itemKeys.putIfAbsent(item.id, GlobalKey.new),
                  item: item,
                  index: index,
                  count: state.counts[index],
                  fontSize: fontSize,
                  isPlaying: state.isPlaying && state.playingItemId == item.id,
                  onIncrement: () => cubit.incrementAt(index),
                  onDecrement: () => cubit.decrementAt(index),
                  onReset: () => cubit.resetAt(index),
                  onCopy: () => unawaited(_copy(context, item)),
                  onToggleAudio: () =>
                      unawaited(cubit.togglePlaybackForItem(item.id)),
                );
              },
            ),
          ),
        ];
    }
  }

  Future<void> _copy(BuildContext context, AzkarItem item) async {
    final state = context.read<ReaderCubit>().state;
    final categoryTitle = state is ReaderLoaded ? state.categoryTitle : '';
    final text = buildAdhkarCopyText(
      categoryTitle: categoryTitle,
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

  Future<void> _handleExit(BuildContext context) async {
    final cubit = context.read<ReaderCubit>();
    final needsConfirmation = switch (cubit.state) {
      ReaderLoaded(:final needsExitConfirmation) => needsExitConfirmation,
      _ => false,
    };
    if (!needsConfirmation) {
      context.popOrHome();
      return;
    }
    var confirmed = false;
    await cubit.withVolumeCovered(() async {
      confirmed = await _confirmExit(context);
    });
    if (confirmed && context.mounted) context.popOrHome();
  }

  Future<void> _openMenu(BuildContext context) async {
    final cubit = context.read<ReaderCubit>();
    await cubit.withVolumeCovered(() async {
      final action = await _showMenu(context);
      if (!context.mounted) return;
      switch (action) {
        case _MenuAction.settings:
          await _openSettingsSheet(context);
        case _MenuAction.reminder:
          await widget.onReminderPressed?.call();
        case _MenuAction.edit:
          // Awaited so volume interception stays off while the editor
          // covers the reader, and resumes when it closes.
          await widget.onEditPressed();
        case _MenuAction.delete:
          await _confirmDelete(context, cubit);
        case _MenuAction.restore:
          await _confirmRestore(context, cubit);
        case null:
          break;
      }
    });
  }

  /// Category actions (spec Part 3): settings always, edit always, delete
  /// for custom categories, restore for an edited built-in one.
  Future<_MenuAction?> _showMenu(BuildContext context) {
    final state = context.read<ReaderCubit>().state;
    final isCustom = state is ReaderLoaded && state.isCustomCategory;
    final isModified = state is ReaderLoaded && state.isBuiltInModified;
    return AppBottomSheet.show<_MenuAction>(
      context,
      title: context.l10n.adhkarOptions,
      closeTooltip: context.l10n.adhkarBack,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AdhkarMenuTile(
            icon: AppIcons.settings,
            label: context.l10n.adhkarSettingsTitle,
            onPressed: () => context.pop(_MenuAction.settings),
          ),
          const AppDivider(),
          AdhkarMenuTile(
            key: const ValueKey('reader_menu_reminder'),
            icon: AppIcons.clock,
            label: context.l10n.reminderSheetTitle,
            onPressed: () => context.pop(_MenuAction.reminder),
          ),
          const AppDivider(),
          AdhkarMenuTile(
            key: const ValueKey('reader_menu_edit'),
            icon: AppIcons.edit,
            label: context.l10n.categoryMenuEdit,
            onPressed: () => context.pop(_MenuAction.edit),
          ),
          if (isCustom) ...[
            const AppDivider(),
            AdhkarMenuTile(
              key: const ValueKey('reader_menu_delete'),
              icon: AppIcons.delete,
              label: context.l10n.categoryMenuDelete,
              isDanger: true,
              onPressed: () => context.pop(_MenuAction.delete),
            ),
          ],
          if (isModified) ...[
            const AppDivider(),
            AdhkarMenuTile(
              key: const ValueKey('reader_menu_restore'),
              icon: AppIcons.refresh,
              label: context.l10n.categoryMenuRestore,
              onPressed: () => context.pop(_MenuAction.restore),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, ReaderCubit cubit) async {
    final confirmed = await AppDialog.showConfirm(
      context,
      title: context.l10n.categoryDeleteTitle,
      message: context.l10n.categoryDeleteMessage,
      confirmLabel: context.l10n.delete,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final result = await cubit.deleteCustomCategory();
    if (!context.mounted) return;
    if (result is FailureResult<void>) {
      AppToast.showError(context, result.failure);
      return;
    }
    await widget.onCategoryDeleted?.call();
    if (!context.mounted) return;
    context.pop();
  }

  Future<void> _confirmRestore(BuildContext context, ReaderCubit cubit) async {
    final confirmed = await AppDialog.showConfirm(
      context,
      title: context.l10n.categoryRestoreTitle,
      message: context.l10n.categoryRestoreMessage,
      confirmLabel: context.l10n.restoreAction,
    );
    if (!confirmed || !context.mounted) return;
    final result = await cubit.restoreBuiltInCategory();
    if (!context.mounted) return;
    if (result is FailureResult<void>) {
      AppToast.showError(context, result.failure);
    }
  }

  Future<void> _openSettingsSheet(BuildContext context) async {
    final cubit = context.read<ReaderCubit>();
    final state = cubit.state;
    if (state is! ReaderLoaded) return;
    await AdhkarSettingsSheet.show(
      context,
      settings: state.settings,
      onSave: cubit.updateSettings,
    );
  }

  Future<bool> _confirmExit(BuildContext context) async {
    final state = context.read<ReaderCubit>().state;
    if (state is! ReaderLoaded || !state.needsExitConfirmation) return true;
    return AppDialog.showConfirm(
      context,
      title: context.l10n.adhkarExitTitle,
      message: context.l10n.adhkarExitMessage,
      confirmLabel: context.l10n.adhkarExitConfirm,
      closeTooltip: context.l10n.adhkarExitCancel,
    );
  }
}

/// Actions offered by the reader options menu.
enum _MenuAction { settings, reminder, edit, delete, restore }
