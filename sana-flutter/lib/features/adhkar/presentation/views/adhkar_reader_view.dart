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
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_content.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_header.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_skeleton.dart';
import 'package:sana/features/adhkar/presentation/widgets/settings/adhkar_settings_sheet.dart';

/// Reading screen (spec Part 1): a fixed, non-scrolling layout whose card
/// scrolls internally. Loading starts above the screen; this view handles
/// every state, the shared settings sheet, the exit confirmation, and the
/// completion auto-close.
class AdhkarReaderView extends StatefulWidget {
  const AdhkarReaderView({required this.categoryKey, super.key});

  final String categoryKey;

  @override
  State<AdhkarReaderView> createState() => _AdhkarReaderViewState();
}

class _AdhkarReaderViewState extends State<AdhkarReaderView> {
  late final AppLifecycleListener _lifecycleListener;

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

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReaderCubit, ReaderState>(
      listenWhen: (previous, current) =>
          previous is ReaderLoaded &&
          current is ReaderLoaded &&
          current.completionSignal > previous.completionSignal,
      listener: (context, state) {
        AppToast.show(
          context,
          context.l10n.adhkarCompleted,
          type: AppToastType.success,
        );
        context.pop();
      },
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
                  AdhkarReaderHeader(
                    title: state is ReaderLoaded ? state.categoryTitle : '',
                    onBackPressed: () => unawaited(_handleExit(context)),
                    onOptionsPressed: () => unawaited(_openSettings(context)),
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
      context.pop();
      return;
    }
    await cubit.setVolumeInterceptionActive(false);
    if (!context.mounted) return;
    final confirmed = await _confirmExit(context);
    if (!cubit.isClosed) await cubit.setVolumeInterceptionActive(true);
    if (confirmed && context.mounted) context.pop();
  }

  Future<void> _openSettings(BuildContext context) async {
    final cubit = context.read<ReaderCubit>();
    final state = cubit.state;
    if (state is! ReaderLoaded) return;
    await cubit.setVolumeInterceptionActive(false);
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
    if (!cubit.isClosed) await cubit.setVolumeInterceptionActive(true);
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
