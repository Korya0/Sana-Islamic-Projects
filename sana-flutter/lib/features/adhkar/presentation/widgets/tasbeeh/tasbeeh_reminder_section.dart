import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_time_picker.dart';
import 'package:sana/core/widgets/overlays/notification_permission_sheet.dart';
import 'package:sana/features/adhkar/domain/constants/tasbeeh_notification.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_reminder_time_row.dart';

/// The view-supplied reminder text, so the cubit never touches l10n.
TasbeehReminderContent tasbeehReminderContent(BuildContext context) {
  final l10n = context.l10n;
  return (
    channel: NotificationChannel(
      id: TasbeehNotification.channelId,
      name: l10n.tasbeehReminderChannelName,
      description: l10n.tasbeehReminderChannelDescription,
    ),
    title: l10n.tasbeehReminderNotificationTitle,
    body: l10n.tasbeehReminderNotificationBody,
    followUpTitle: l10n.tasbeehReminderFollowUpTitle,
    followUpBody: l10n.tasbeehReminderNotificationBody,
  );
}

/// The shared notification-permission guidance for the tasbih reminder,
/// requiring notifications, exact alarms, and battery-optimization exemption.
/// Re-checks on app resume and closes automatically once all three are granted.
Future<void> showTasbeehReminderPermissionSheet(
  BuildContext context,
  TasbeehReminderCubit cubit,
) => AppBottomSheet.show<void>(
  context,
  title: context.l10n.reminderSheetTitle,
  closeTooltip: context.l10n.back,
  body: BlocListener<TasbeehReminderCubit, TasbeehReminderState>(
    bloc: cubit,
    listenWhen: (previous, current) =>
        previous is TasbeehReminderReady &&
        previous.blocked &&
        current is TasbeehReminderReady &&
        !current.blocked,
    listener: (context, _) => context.pop(),
    child: BlocBuilder<TasbeehReminderCubit, TasbeehReminderState>(
      bloc: cubit,
      builder: (context, state) => state is TasbeehReminderReady
          ? _PermissionBody(cubit: cubit, state: state)
          : const AppGap(AppSpacing.s24),
    ),
  ),
);

/// Ensures all three platform notification preconditions are granted, showing
/// the guidance sheet first when any is missing. Returns whether the caller
/// may proceed.
Future<bool> ensureTasbeehReminderPermission(
  BuildContext context,
  TasbeehReminderCubit cubit,
) async {
  await cubit.refreshPermissionFlags();
  if (!context.mounted) return false;
  var state = cubit.state;
  if (state is! TasbeehReminderReady) return false;
  if (!state.blocked) return true;
  await showTasbeehReminderPermissionSheet(context, cubit);
  if (!context.mounted) return false;
  await cubit.refreshPermissionFlags();
  state = cubit.state;
  return state is TasbeehReminderReady && !state.blocked;
}

/// Opens the tasbeeh reminder sheet (3-permission gate first, then the
/// time-picker + Save sheet), shared by the tasbeeh screen and the home header.
/// Callers own cubit's preload and any volume cover around this call.
Future<void> showTasbeehReminderSheet(
  BuildContext context,
  TasbeehReminderCubit cubit,
) async {
  if (!await ensureTasbeehReminderPermission(context, cubit)) return;
  if (!context.mounted) return;
  final saveEnabled = ValueNotifier<bool>(false);
  final sectionKey = GlobalKey<TasbeehReminderSectionState>();
  await AppBottomSheet.show<void>(
    context,
    title: context.l10n.tasbeehReminderLabel,
    closeTooltip: context.l10n.back,
    saveText: context.l10n.save,
    saveEnabled: saveEnabled,
    onSave: () => unawaited(_saveTasbeehReminder(context, sectionKey)),
    body: TasbeehReminderSection(
      key: sectionKey,
      cubit: cubit,
      saveEnabled: saveEnabled,
    ),
  );
}

Future<void> _saveTasbeehReminder(
  BuildContext context,
  GlobalKey<TasbeehReminderSectionState> sectionKey,
) async {
  final section = sectionKey.currentState;
  if (section == null) return;
  final saved = await section.save();
  if (saved && context.mounted) context.pop();
}

/// Tasbih daily reminder time selector with header Save and a remove action
/// when active (replaces the redundant toggle per owner decision).
class TasbeehReminderSection extends StatefulWidget {
  const TasbeehReminderSection({
    required this.cubit,
    this.saveEnabled,
    super.key,
  });

  final TasbeehReminderCubit cubit;

  /// When provided, changes stay as a local draft and the host's Save calls
  /// [TasbeehReminderSectionState.save]; otherwise changes apply immediately.
  final ValueNotifier<bool>? saveEnabled;

  @override
  State<TasbeehReminderSection> createState() => TasbeehReminderSectionState();
}

class TasbeehReminderSectionState extends State<TasbeehReminderSection> {
  late final AppLifecycleListener _lifecycle;
  int? _draftMinutes;
  bool? _savedEnabled;
  int? _savedMinutes;
  bool _saving = false;

  bool get _isDraftMode => widget.saveEnabled != null;

  bool get _isDirty {
    final savedEnabled = _savedEnabled;
    if (savedEnabled == null) return false;
    if (!savedEnabled) return _draftMinutes != null;
    return _draftMinutes != null && _draftMinutes != _savedMinutes;
  }

  @override
  void initState() {
    super.initState();
    final state = widget.cubit.state;
    if (state is TasbeehReminderReady) {
      _savedEnabled = state.settings.enabled;
      _savedMinutes = state.settings.enabled
          ? state.settings.minutesOfDay
          : null;
      _draftMinutes = _savedMinutes;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshSave();
    });
    // Returning from the system settings re-checks the permission flags.
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(widget.cubit.refreshPermissionFlags()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _refreshSave() {
    final state = widget.cubit.state;
    final canSave =
        _isDraftMode &&
        _isDirty &&
        !_saving &&
        state is TasbeehReminderReady &&
        !state.blocked;
    widget.saveEnabled?.value = canSave;
  }

  Future<void> _pickTime(
    BuildContext context,
    TasbeehReminderReady state,
    TasbeehReminderContent content,
  ) async {
    final initial = _isDraftMode
        ? _draftMinutes
        : (state.settings.enabled ? state.settings.minutesOfDay : null);
    final picked = await pickMinutesOfDay(context, initial: initial);
    if (picked == null || !context.mounted) return;
    if (_isDraftMode) {
      setState(() => _draftMinutes = picked);
      _refreshSave();
      return;
    }
    await widget.cubit.setTime(picked, content);
  }

  Future<void> _remove(
    BuildContext context,
    TasbeehReminderContent content,
  ) async {
    if (_saving) return;
    setState(() => _saving = true);
    _refreshSave();
    final removed = await widget.cubit.setEnabled(false, content);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (removed) {
        _savedEnabled = false;
        _savedMinutes = null;
        _draftMinutes = null;
      }
    });
    _refreshSave();
    if (removed && _isDraftMode && context.mounted) context.pop();
  }

  /// Persists the draft as an enabled reminder (host Save). Returns whether
  /// it was written.
  Future<bool> save() async {
    final minutes = _draftMinutes;
    if (!_isDraftMode || _saving || !_isDirty || minutes == null) return false;
    final state = widget.cubit.state;
    if (state is! TasbeehReminderReady || state.blocked) return false;
    setState(() => _saving = true);
    _refreshSave();
    final saved = await widget.cubit.saveSettings(
      enabled: true,
      minutesOfDay: minutes,
      content: tasbeehReminderContent(context),
    );
    if (!mounted) return saved;
    setState(() {
      _saving = false;
      if (saved) {
        _savedEnabled = true;
        _savedMinutes = minutes;
      }
    });
    _refreshSave();
    return saved;
  }

  @override
  Widget build(BuildContext context) {
    final content = tasbeehReminderContent(context);
    return BlocBuilder<TasbeehReminderCubit, TasbeehReminderState>(
      bloc: widget.cubit,
      builder: (context, state) {
        if (state is! TasbeehReminderReady) {
          return const AppGap(AppSpacing.s24);
        }
        if (state.blocked) {
          return _PermissionBody(
            cubit: widget.cubit,
            state: state,
            listenLifecycle: false,
          );
        }
        final time = _isDraftMode
            ? _draftMinutes
            : (state.settings.enabled ? state.settings.minutesOfDay : null);
        final disabled = state.isSaving || _saving;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AdhkarReminderTimeRow(
              valueText: time == null
                  ? context.l10n.reminderNoTime
                  : formatMinutesOfDay(context, time),
              onPickPressed: disabled
                  ? null
                  : () => unawaited(_pickTime(context, state, content)),
              pickKey: const ValueKey('tasbeeh_reminder_time'),
            ),
            if (state.settings.enabled) ...[
              const AppGap(AppSpacing.s8),
              AppPressable(
                key: const ValueKey('tasbeeh_reminder_remove'),
                onPressed: disabled
                    ? null
                    : () => unawaited(_remove(context, content)),
                child: Row(
                  children: [
                    Icon(
                      AppIcons.delete,
                      size: AppSpacing.icon16,
                      color: context.colors.errorText,
                    ),
                    const AppGap.horizontal(AppSpacing.s4),
                    Text(
                      context.l10n.reminderRemove,
                      style: AppTextStyles.font12W700Error(context),
                    ),
                  ],
                ),
              ),
            ],
            if (state.failure != null)
              NotificationPermissionNotice(
                message: state.failure!.message(context.l10n),
                isError: true,
              ),
          ],
        );
      },
    );
  }
}

class _PermissionBody extends StatefulWidget {
  const _PermissionBody({
    required this.cubit,
    required this.state,
    this.listenLifecycle = true,
  });

  final TasbeehReminderCubit cubit;
  final TasbeehReminderReady state;
  final bool listenLifecycle;

  @override
  State<_PermissionBody> createState() => _PermissionBodyState();
}

class _PermissionBodyState extends State<_PermissionBody> {
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    // Re-check all three permission flags on resume when used standalone
    // (TasbeehReminderSection already attaches its own listener).
    if (widget.listenLifecycle) {
      _lifecycle = AppLifecycleListener(
        onResume: () => unawaited(widget.cubit.refreshPermissionFlags()),
      );
    }
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => NotificationPermissionContent.fromFlags(
    flags: widget.state.permissionFlags,
    permissionRequested: widget.state.permissionRequested,
    permissionFinalDenial: widget.state.permissionFinalDenial,
    onRequestPermission: () => unawaited(widget.cubit.requestPermission()),
    onOpenSettings: () => unawaited(widget.cubit.openNotificationSettings()),
    onRequestExactAlarms: () => unawaited(widget.cubit.requestExactAlarms()),
    onRequestBatteryExemption: () =>
        unawaited(widget.cubit.requestBatteryExemption()),
  );
}
