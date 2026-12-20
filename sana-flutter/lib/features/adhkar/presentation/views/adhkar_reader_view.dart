import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_content.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_menu_tile.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_screen_header.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_skeleton.dart';
import 'package:sana/features/adhkar/presentation/widgets/settings/adhkar_settings_sheet.dart';

/// Reading screen (spec Part 1): a fixed, non-scrolling layout whose card
/// scrolls internally. Loading starts above the screen; this view handles
/// every state, the shared settings sheet, the exit confirmation, and the
/// completion dialog (which no longer closes the reader by itself).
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
  bool _completionDialogOpen = false;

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

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReaderCubit, ReaderState>(
      listenWhen: (previous, current) =>
          previous is ReaderLoaded &&
          current is ReaderLoaded &&
          current.completionSignal > previous.completionSignal,
      listener: (context, state) => unawaited(_showCompletionDialog(context)),
      builder: (context, state) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          unawaited(_handleExit(context));
        },
        child: Scaffold(
          body: Column(
            children: [
              AdhkarScreenHeader(
                title: state is ReaderLoaded ? state.categoryTitle : '',
                onBackPressed: () => unawaited(_handleExit(context)),
                onOptionsPressed: () => unawaited(_openMenu(context)),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: context.screenPaddingX,
                    end: context.screenPaddingX,
                    bottom: context.screenBottom,
                  ),
                  child: Column(
                    children: [
                      const AppGap(AppSpacing.s12),
                      Expanded(
                        child: switch (state) {
                          ReaderInitial() ||
                          ReaderLoading() => const AdhkarReaderSkeleton(),
                          ReaderFailed(:final failure) => AppStateContent.error(
                            context,
                            message: failure.message(context.l10n),
                            onRetry: () => context.read<ReaderCubit>().load(
                              widget.categoryKey,
                            ),
                          ),
                          ReaderLoaded() => AdhkarReaderContent(state: state),
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
