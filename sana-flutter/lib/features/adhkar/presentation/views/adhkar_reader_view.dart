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
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_content.dart';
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
                    title: state is ReaderLoaded ? state.categoryTitle : '',
                    onBackPressed: () => unawaited(_handleExit(context)),
                    onOptionsPressed: () => unawaited(_openMenu(context)),
                  ),
                  const AppGap(AppSpacing.s12),
                  Expanded(
                    child: switch (state) {
                      ReaderInitial() ||
                      ReaderLoading() => const AdhkarReaderSkeleton(),
                      ReaderFailed(:final failure) => AppStateContent(
                        icon: AppIcons.error,
                        iconColor: context.colors.errorText,
                        title: context.l10n.stateErrorTitle,
                        message: failure.message(context.l10n),
                        buttonLabel: context.l10n.stateRetry,
                        onPressed: () => context.read<ReaderCubit>().load(
                          widget.categoryKey,
                        ),
                        variant: AppStateVariant.inline,
                      ),
                      ReaderLoaded() => AdhkarReaderContent(state: state),
                    },
                  ),
                ],
              ),
            ),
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
    await cubit.setVolumeInterceptionActive(false);
    if (!context.mounted) return;
    final confirmed = await _confirmExit(context);
    if (!cubit.isClosed) await cubit.setVolumeInterceptionActive(true);
    if (confirmed && context.mounted) context.popOrHome();
  }

  Future<void> _openMenu(BuildContext context) async {
    final cubit = context.read<ReaderCubit>();
    await cubit.setVolumeInterceptionActive(false);
    if (!context.mounted) return;
    final action = await _showMenu(context);
    if (context.mounted) {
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
    }
    if (!cubit.isClosed) await cubit.setVolumeInterceptionActive(true);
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
          _MenuTile(
            icon: AppIcons.settings,
            label: context.l10n.adhkarSettingsTitle,
            onPressed: () => context.pop(_MenuAction.settings),
          ),
          const AppDivider(),
          _MenuTile(
            key: const ValueKey('reader_menu_reminder'),
            icon: AppIcons.clock,
            label: context.l10n.reminderSheetTitle,
            onPressed: () => context.pop(_MenuAction.reminder),
          ),
          const AppDivider(),
          _MenuTile(
            key: const ValueKey('reader_menu_edit'),
            icon: AppIcons.edit,
            label: context.l10n.categoryMenuEdit,
            onPressed: () => context.pop(_MenuAction.edit),
          ),
          if (isCustom) ...[
            const AppDivider(),
            _MenuTile(
              key: const ValueKey('reader_menu_delete'),
              icon: AppIcons.delete,
              label: context.l10n.categoryMenuDelete,
              isDanger: true,
              onPressed: () => context.pop(_MenuAction.delete),
            ),
          ],
          if (isModified) ...[
            const AppDivider(),
            _MenuTile(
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
    final confirmed = await _confirm(
      context,
      title: context.l10n.categoryDeleteTitle,
      message: context.l10n.categoryDeleteMessage,
      confirmLabel: context.l10n.delete,
    );
    if (!confirmed || !context.mounted) return;
    final result = await cubit.deleteCustomCategory();
    if (!context.mounted) return;
    if (result is FailureResult<void>) {
      AppToast.show(
        context,
        result.failure.message(context.l10n),
        type: AppToastType.error,
      );
      return;
    }
    await widget.onCategoryDeleted?.call();
    if (!context.mounted) return;
    context.pop();
  }

  Future<void> _confirmRestore(BuildContext context, ReaderCubit cubit) async {
    final confirmed = await _confirm(
      context,
      title: context.l10n.categoryRestoreTitle,
      message: context.l10n.categoryRestoreMessage,
      confirmLabel: context.l10n.restoreAction,
    );
    if (!confirmed || !context.mounted) return;
    final result = await cubit.restoreBuiltInCategory();
    if (!context.mounted) return;
    if (result is FailureResult<void>) {
      AppToast.show(
        context,
        result.failure.message(context.l10n),
        type: AppToastType.error,
      );
    }
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final result = await AppDialog.show(
      context,
      title: title,
      content: Text(message, style: AppTextStyles.font14W500Secondary(context)),
      outlineLabel: context.l10n.cancel,
      onOutlinePressed: () => context.pop(false),
      primaryLabel: confirmLabel,
      onPrimaryPressed: () => context.pop(true),
      closeTooltip: context.l10n.cancel,
    );
    return result ?? false;
  }

  Future<void> _openSettingsSheet(BuildContext context) async {
    final cubit = context.read<ReaderCubit>();
    final state = cubit.state;
    if (state is! ReaderLoaded) return;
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
    ReaderCubit cubit,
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

  Future<bool> _confirmExit(BuildContext context) async {
    final state = context.read<ReaderCubit>().state;
    if (state is! ReaderLoaded || !state.needsExitConfirmation) return true;
    final result = await AppDialog.show(
      context,
      title: context.l10n.adhkarExitTitle,
      content: Text(
        context.l10n.adhkarExitMessage,
        style: AppTextStyles.font14W500Secondary(context),
      ),
      outlineLabel: context.l10n.adhkarExitCancel,
      onOutlinePressed: () => context.pop(false),
      primaryLabel: context.l10n.adhkarExitConfirm,
      onPrimaryPressed: () => context.pop(true),
      closeTooltip: context.l10n.adhkarExitCancel,
    );
    return result ?? false;
  }
}

/// Actions offered by the reader options menu.
enum _MenuAction { settings, reminder, edit, delete, restore }

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isDanger = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final color = isDanger
        ? context.colors.errorText
        : context.colors.iconBrand;
    return AppPressable(
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Icon(icon, size: AppSpacing.icon20, color: color),
            const AppGap.horizontal(AppSpacing.s12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.font14W700Primary(
                  context,
                ).copyWith(color: isDanger ? context.colors.errorText : null),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
