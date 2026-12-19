import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_constants.dart';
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
import 'package:sana/features/adhkar/domain/constants/tasbeeh_notification.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_state.dart';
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
    if (value && !state.permissionGranted) {
      await showTasbeehReminderPermissionSheet(context, widget.cubit);
      if (!context.mounted) return;
      final after = widget.cubit.state;
      if (after is! TasbeehReminderReady || !after.permissionGranted) return;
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
            MergeSemantics(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.tasbeehReminderLabel,
                      style: AppTextStyles.font14W700Primary(context),
                    ),
                  ),
                  Switch.adaptive(
                    key: const ValueKey('tasbeeh_reminder_toggle'),
                    value: enabled,
                    onChanged: disabled
                        ? null
                        : (value) => unawaited(
                            _toggle(context, state, value, content),
                          ),
                  ),
                ],
              ),
            ),
            const AppGap(AppSpacing.s8),
            Row(
              children: [
                Icon(
                  AppIcons.clock,
                  size: AppSpacing.icon24,
                  color: context.colors.iconBrand,
                ),
                const AppGap.horizontal(AppSpacing.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.reminderTimeLabel,
                        style: AppTextStyles.font12W500Secondary(context),
                      ),
                      Text(
                        TimeOfDay(
                          hour: time ~/ AppConstants.minutesPerHour,
                          minute: time % AppConstants.minutesPerHour,
                        ).format(context),
                        style: AppTextStyles.font14W700Primary(context),
                      ),
                    ],
                  ),
                ),
                AppPressable(
                  key: const ValueKey('tasbeeh_reminder_time'),
                  onPressed: disabled
                      ? null
                      : () => unawaited(_pickTime(context, state, content)),
                  child: Text(
                    context.l10n.reminderPickTime,
                    style: AppTextStyles.font12W700Brand(context),
                  ),
                ),
              ],
            ),
            if (state.permissionGranted && state.needsGuidance) ...[
              const AppGap(AppSpacing.s8),
              NotificationPermissionContent(
                permissionGranted: state.permissionGranted,
                permissionRequested: state.permissionRequested,
                permissionFinalDenial: state.permissionFinalDenial,
                exactAlarmsAvailable: state.exactAlarmsAvailable,
                batteryExempt: state.batteryExempt,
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
  Widget build(BuildContext context) => NotificationPermissionContent(
    permissionGranted: state.permissionGranted,
    permissionRequested: state.permissionRequested,
    permissionFinalDenial: state.permissionFinalDenial,
    exactAlarmsAvailable: state.exactAlarmsAvailable,
    batteryExempt: state.batteryExempt,
    onRequestPermission: () => unawaited(cubit.requestPermission()),
    onOpenSettings: () => unawaited(cubit.openNotificationSettings()),
    onRequestExactAlarms: () => unawaited(cubit.requestExactAlarms()),
    onRequestBatteryExemption: () => unawaited(cubit.requestBatteryExemption()),
  );
}
