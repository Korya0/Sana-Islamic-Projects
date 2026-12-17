import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/error/result.dart';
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
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_notification.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_weekdays.dart';
import 'package:sana/features/adhkar/domain/entities/reminder_data.dart';
import 'package:sana/features/adhkar/presentation/cubits/reminder/reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reminder/reminder_state.dart';

/// Reminder sheet (spec Part 4, lines 111-113): one time row per variant,
/// weekday chips Saturday-first in 4+3, Save in the header only when the
/// schedule is valid and changed, and the permission/guidance content
/// inline under the header.
abstract final class ReminderSheet {
  static Future<void> show(BuildContext context, ReminderCubit cubit) {
    final saveEnabled = ValueNotifier<bool>(false);
    return AppBottomSheet.show<void>(
      context,
      title: context.l10n.reminderSheetTitle,
      closeTooltip: context.l10n.adhkarBack,
      saveText: context.l10n.save,
      saveEnabled: saveEnabled,
      onSave: () {
        final body = _ReminderBody.instance;
        if (body != null) unawaited(body.submit());
      },
      onClose: () {
        final body = _ReminderBody.instance;
        if (body != null) unawaited(body.requestClose());
      },
      isDismissible: false,
      enableDrag: false,
      body: _ReminderBody(cubit: cubit, saveEnabled: saveEnabled),
    );
  }
}

class _ReminderBody extends StatefulWidget {
  const _ReminderBody({required this.cubit, required this.saveEnabled});

  static _ReminderBodyState? instance;

  final ReminderCubit cubit;
  final ValueNotifier<bool> saveEnabled;

  @override
  State<_ReminderBody> createState() => _ReminderBodyState();
}

class _ReminderBodyState extends State<_ReminderBody> {
  late final StreamSubscription<ReminderState> _subscription;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _ReminderBody.instance = this;
    _sync(widget.cubit.state);
    _subscription = widget.cubit.stream.listen(_sync);
  }

  @override
  void dispose() {
    if (_ReminderBody.instance == this) _ReminderBody.instance = null;
    unawaited(_subscription.cancel());
    super.dispose();
  }

  void _sync(ReminderState state) {
    widget.saveEnabled.value = state is ReminderReady && state.canSave;
  }

  Future<void> submit() async {
    if (_submitting) return;
    final state = widget.cubit.state;
    if (state is! ReminderReady || !state.canSave) return;
    _submitting = true;
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final result = await widget.cubit.save(
      channel: NotificationChannel(
        id: AdhkarNotification.channelId,
        name: l10n.adhkarReminderChannelName,
        description: l10n.adhkarReminderChannelDescription,
      ),
      title: l10n.reminderNotificationTitle,
      body: l10n.reminderNotificationBody,
    );
    _submitting = false;
    if (result is Success<void> && mounted) navigator.pop();
  }

  Future<void> requestClose() async {
    if (_submitting) return;
    final state = widget.cubit.state;
    if (state is! ReminderReady || !state.isDirty) {
      Navigator.of(context).pop();
      return;
    }
    final discard = await AppDialog.show(
      context,
      title: context.l10n.discardChangesTitle,
      content: Text(
        context.l10n.discardChangesMessage,
        style: AppTextStyles.font14W500Secondary(context),
      ),
      outlineLabel: context.l10n.discardChangesCancel,
      onOutlinePressed: () => context.pop(false),
      primaryLabel: context.l10n.discardChangesConfirm,
      onPrimaryPressed: () => context.pop(true),
      closeTooltip: context.l10n.discardChangesCancel,
    );
    if ((discard ?? false) && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReminderCubit, ReminderState>(
      bloc: widget.cubit,
      builder: (context, state) => switch (state) {
        ReminderLoading() => const AppGap(AppSpacing.s24),
        ReminderFailed(:final failure) => Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Text(
            failure.message(context.l10n),
            style: AppTextStyles.font14W500Secondary(context),
          ),
        ),
        ReminderReady() => _ready(context, state),
      },
    );
  }

  Widget _ready(BuildContext context, ReminderReady state) {
    final cubit = widget.cubit;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!state.permissionGranted)
            _Notice(
              message: context.l10n.reminderPermissionNeeded,
              action: context.l10n.reminderAllow,
              onPressed: () => unawaited(cubit.requestPermission()),
            ),
          if (!state.exactAlarmsAvailable)
            _Notice(
              message: context.l10n.reminderExactAlarmNeeded,
              action: context.l10n.reminderAllow,
              onPressed: () => unawaited(cubit.requestExactAlarms()),
            ),
          if (!state.batteryExempt)
            _Notice(
              message: context.l10n.reminderBatteryGuidance,
              action: context.l10n.reminderOpenSettings,
              onPressed: () => unawaited(cubit.requestBatteryExemption()),
            ),
          if (state.failure != null)
            _Notice(
              message: state.failure!.message(context.l10n),
              isError: true,
            ),
          for (final draft in state.drafts) ...[
            if (draft.variant != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s4),
                child: Text(
                  draft.variant == ReminderVariant.morning
                      ? context.l10n.reminderMorning
                      : context.l10n.reminderEvening,
                  style: AppTextStyles.font14W700Primary(context),
                ),
              ),
            _timeRow(context, draft),
            const AppGap(AppSpacing.s8),
            Text(
              context.l10n.reminderWeekdaysLabel,
              style: AppTextStyles.font12W500Secondary(context),
            ),
            const AppGap(AppSpacing.s4),
            ..._chips(context, draft),
            if (draft.saved) ...[
              const AppGap(AppSpacing.s8),
              AppPressable(
                key: ValueKey(
                  'reminder_remove_${draft.variant?.name ?? 'single'}',
                ),
                onPressed: () => unawaited(cubit.remove(draft.variant)),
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
            const AppGap(AppSpacing.s16),
          ],
        ],
      ),
    );
  }

  Widget _timeRow(BuildContext context, ReminderDraft draft) {
    final time = draft.minutesOfDay;
    return Row(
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
                time == null
                    ? context.l10n.reminderNoTime
                    : TimeOfDay(
                        hour: time ~/ AppConstants.minutesPerHour,
                        minute: time % AppConstants.minutesPerHour,
                      ).format(context),
                style: AppTextStyles.font14W700Primary(context),
              ),
            ],
          ),
        ),
        AppPressable(
          key: ValueKey(
            'reminder_pick_time_${draft.variant?.name ?? 'single'}',
          ),
          onPressed: () => unawaited(_pickTime(context, draft)),
          child: Text(
            context.l10n.reminderPickTime,
            style: AppTextStyles.font12W700Brand(context),
          ),
        ),
      ],
    );
  }

  Future<void> _pickTime(BuildContext context, ReminderDraft draft) async {
    final time = draft.minutesOfDay;
    final picked = await showTimePicker(
      context: context,
      initialTime: time == null
          ? TimeOfDay.now()
          : TimeOfDay(
              hour: time ~/ AppConstants.minutesPerHour,
              minute: time % AppConstants.minutesPerHour,
            ),
    );
    if (picked == null) return;
    widget.cubit.setTime(
      draft.variant,
      picked.hour * AppConstants.minutesPerHour + picked.minute,
    );
  }

  List<Widget> _chips(BuildContext context, ReminderDraft draft) => [
    _chipRow(context, draft, AdhkarWeekdays.saturdayFirst.take(4)),
    const AppGap(AppSpacing.s4),
    _chipRow(context, draft, AdhkarWeekdays.saturdayFirst.skip(4)),
  ];

  Widget _chipRow(
    BuildContext context,
    ReminderDraft draft,
    Iterable<int> days,
  ) => Row(
    children: [
      for (final day in days)
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.s4),
            child: _chip(context, draft, day),
          ),
        ),
    ],
  );

  Widget _chip(BuildContext context, ReminderDraft draft, int day) {
    final selected = draft.weekdays.contains(day);
    return AppPressable(
      key: ValueKey('reminder_weekday_${draft.variant?.name ?? 'single'}_$day'),
      onPressed: () => widget.cubit.toggleWeekday(draft.variant, day),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
        decoration: BoxDecoration(
          color: selected ? context.colors.surfaceSelected : null,
          border: Border.all(
            width: AppSpacing.bw1,
            color: selected
                ? context.colors.borderBrand
                : context.colors.dividerColor,
          ),
          borderRadius: BorderRadius.circular(AppRadius.r8),
        ),
        child: Text(
          _weekdayLabel(context, day),
          style: selected
              ? AppTextStyles.font12W700Brand(context)
              : AppTextStyles.font12W500Secondary(context),
        ),
      ),
    );
  }

  String _weekdayLabel(BuildContext context, int weekday) => switch (weekday) {
    DateTime.saturday => context.l10n.weekdaySaturday,
    DateTime.sunday => context.l10n.weekdaySunday,
    DateTime.monday => context.l10n.weekdayMonday,
    DateTime.tuesday => context.l10n.weekdayTuesday,
    DateTime.wednesday => context.l10n.weekdayWednesday,
    DateTime.thursday => context.l10n.weekdayThursday,
    _ => context.l10n.weekdayFriday,
  };
}

/// Permission or error line under the header, without an extra card
/// (spec line 112).
class _Notice extends StatelessWidget {
  const _Notice({
    required this.message,
    this.action,
    this.onPressed,
    this.isError = false,
  });

  final String message;
  final String? action;
  final VoidCallback? onPressed;
  final bool isError;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          message,
          style: isError
              ? AppTextStyles.font12W700Error(context)
              : AppTextStyles.font12W500Secondary(context),
        ),
        if (action != null)
          AppPressable(
            onPressed: onPressed,
            child: Text(action!, style: AppTextStyles.font12W700Brand(context)),
          ),
      ],
    ),
  );
}
