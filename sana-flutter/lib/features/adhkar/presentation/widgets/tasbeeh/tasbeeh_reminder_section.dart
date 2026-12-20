import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/adhkar/domain/constants/tasbeeh_notification.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_reminder_time_row.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_switch_row.dart';
import 'package:sana/features/adhkar/presentation/widgets/reminder/notification_permission_content.dart';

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
    followUpBody: l10n.tasbeehReminderFollowUpBody,
  );
}

/// The shared notification-permission guidance for the tasbih reminder,
/// mirroring the adhkar reminder flow.
Future<void> showTasbeehReminderPermissionSheet(
  BuildContext context,
  TasbeehReminderCubit cubit,
) => AppBottomSheet.show<void>(
  context,
  title: context.l10n.reminderSheetTitle,
  closeTooltip: context.l10n.adhkarBack,
  body: BlocListener<TasbeehReminderCubit, TasbeehReminderState>(
    bloc: cubit,
    listenWhen: (previous, current) =>
        previous is TasbeehReminderReady &&
        !previous.permissionGranted &&
        current is TasbeehReminderReady &&
        current.permissionGranted,
    listener: (context, _) => context.pop(),
    child: BlocBuilder<TasbeehReminderCubit, TasbeehReminderState>(
      bloc: cubit,
      builder: (context, state) => state is TasbeehReminderReady
          ? _PermissionBody(cubit: cubit, state: state)
          : const AppGap(AppSpacing.s24),
    ),
  ),
);

/// Makes sure the notification permission is granted, showing the guidance
/// sheet first when it is missing. Returns whether the caller may proceed.
Future<bool> ensureTasbeehReminderPermission(
  BuildContext context,
  TasbeehReminderCubit cubit,
) async {
  await cubit.refreshPermissionFlags();
  if (!context.mounted) return false;
  var state = cubit.state;
  if (state is! TasbeehReminderReady) return false;
  if (state.permissionGranted) return true;
  await showTasbeehReminderPermissionSheet(context, cubit);
  if (!context.mounted) return false;
  await cubit.refreshPermissionFlags();
  state = cubit.state;
  return state is TasbeehReminderReady && state.permissionGranted;
}

/// Opens the tasbeeh reminder sheet (permission gate first, then the
/// draft-save sheet), shared by the tasbeeh screen and the home header.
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
    closeTooltip: context.l10n.adhkarBack,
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

/// «تذكير يومي» switch + time row for the tasbeeh settings sheet
/// (spec Part 5). The host owns the sheet; this section owns its cubit.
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
  bool _draftEnabled = false;
  int _draftMinutes = TasbeehReminderSettings.defaultMinutesOfDay;
  bool? _savedEnabled;
  int? _savedMinutes;
  bool _saving = false;

  bool get _isDraftMode => widget.saveEnabled != null;

  bool get _isDirty =>
      _savedEnabled != null &&
      (_draftEnabled != _savedEnabled || _draftMinutes != _savedMinutes);

  @override
  void initState() {
    super.initState();
    final state = widget.cubit.state;
    if (state is TasbeehReminderReady) {
      _draftEnabled = state.settings.enabled;
      _draftMinutes = state.settings.minutesOfDay;
      _savedEnabled = _draftEnabled;
      _savedMinutes = _draftMinutes;
    }
    widget.saveEnabled?.value = false;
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
    widget.saveEnabled?.value = _isDraftMode && _isDirty && !_saving;
  }

  Future<void> _toggle(
    BuildContext context,
    TasbeehReminderReady state,
    bool value,
    TasbeehReminderContent content,
  ) async {
    if (value &&
        !state.permissionGranted &&
        !await ensureTasbeehReminderPermission(context, widget.cubit)) {
      return;
    }
    if (_isDraftMode) {
      setState(() => _draftEnabled = value);
      _refreshSave();
      return;
    }
    await widget.cubit.setEnabled(value, content);
  }

  Future<void> _pickTime(
    BuildContext context,
    TasbeehReminderReady state,
    TasbeehReminderContent content,
  ) async {
    final minutes = _isDraftMode ? _draftMinutes : state.settings.minutesOfDay;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: minutes ~/ AppConstants.minutesPerHour,
        minute: minutes % AppConstants.minutesPerHour,
      ),
    );
    if (picked == null || !context.mounted) return;
    final value = picked.hour * AppConstants.minutesPerHour + picked.minute;
    if (_isDraftMode) {
      setState(() => _draftMinutes = value);
      _refreshSave();
      return;
    }
    await widget.cubit.setTime(value, content);
  }

  /// Persists the draft (host Save). Returns whether it was written.
  Future<bool> save() async {
    if (!_isDraftMode || _saving || !_isDirty) return false;
    final state = widget.cubit.state;
    if (state is! TasbeehReminderReady) return false;
    setState(() => _saving = true);
    _refreshSave();
    final saved = await widget.cubit.saveSettings(
      enabled: _draftEnabled,
      minutesOfDay: _draftMinutes,
      content: tasbeehReminderContent(context),
    );
    if (!mounted) return saved;
    setState(() {
      _saving = false;
      if (saved) {
        _savedEnabled = _draftEnabled;
        _savedMinutes = _draftMinutes;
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
        final time = _isDraftMode ? _draftMinutes : state.settings.minutesOfDay;
        final enabled =
            (_isDraftMode ? _draftEnabled : state.settings.enabled) &&
            state.permissionGranted;
        final disabled = state.isSaving || _saving;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AdhkarSwitchRow(
              label: context.l10n.tasbeehReminderLabel,
              value: enabled,
              onChanged: disabled
                  ? null
                  : (value) =>
                        unawaited(_toggle(context, state, value, content)),
              switchKey: const ValueKey('tasbeeh_reminder_toggle'),
              mergeSemantics: true,
            ),
            const AppGap(AppSpacing.s8),
            AdhkarReminderTimeRow(
              valueText: TimeOfDay(
                hour: time ~/ AppConstants.minutesPerHour,
                minute: time % AppConstants.minutesPerHour,
              ).format(context),
              onPickPressed: disabled
                  ? null
                  : () => unawaited(_pickTime(context, state, content)),
              pickKey: const ValueKey('tasbeeh_reminder_time'),
            ),
            if (state.permissionGranted && state.needsGuidance) ...[
              const AppGap(AppSpacing.s8),
              NotificationPermissionContent.fromFlags(
                flags: state.permissionFlags,
                permissionRequested: state.permissionRequested,
                permissionFinalDenial: state.permissionFinalDenial,
                onRequestPermission: () =>
                    unawaited(widget.cubit.requestPermission()),
                onOpenSettings: () =>
                    unawaited(widget.cubit.openNotificationSettings()),
                onRequestExactAlarms: () =>
                    unawaited(widget.cubit.requestExactAlarms()),
                onRequestBatteryExemption: () =>
                    unawaited(widget.cubit.requestBatteryExemption()),
              ),
            ],
            if (state.failure != null)
              ReminderNotice(
                message: state.failure!.message(context.l10n),
                isError: true,
              ),
          ],
        );
      },
    );
  }
}

class _PermissionBody extends StatelessWidget {
  const _PermissionBody({required this.cubit, required this.state});

  final TasbeehReminderCubit cubit;
  final TasbeehReminderReady state;

  @override
  Widget build(BuildContext context) => NotificationPermissionContent.fromFlags(
    flags: state.permissionFlags,
    permissionRequested: state.permissionRequested,
    permissionFinalDenial: state.permissionFinalDenial,
    onRequestPermission: () => unawaited(cubit.requestPermission()),
    onOpenSettings: () => unawaited(cubit.openNotificationSettings()),
    onRequestExactAlarms: () => unawaited(cubit.requestExactAlarms()),
    onRequestBatteryExemption: () => unawaited(cubit.requestBatteryExemption()),
  );
}
