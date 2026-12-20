import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_notification.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_weekdays.dart';
import 'package:sana/features/adhkar/domain/entities/reminder_data.dart';
import 'package:sana/features/adhkar/presentation/cubits/reminder/reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reminder/reminder_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_bordered_container.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_reminder_time_row.dart';
import 'package:sana/features/adhkar/presentation/widgets/reminder/notification_permission_content.dart';

/// Reminder sheet (spec Part 4, lines 111-113): one time row per variant,
/// weekday chips Saturday-first in 4+3, Save in the header only when the
/// schedule is valid and changed, and the permission/guidance content
/// inline under the header.
abstract final class ReminderSheet {
  static Future<void> show(
    BuildContext context,
    ReminderCubit cubit, {
    String categoryTitle = '',
  }) {
    final saveEnabled = ValueNotifier<bool>(false);
    final bodyKey = GlobalKey<_ReminderBodyState>();
    return AppBottomSheet.show<void>(
      context,
      title: context.l10n.reminderSheetTitle,
      closeTooltip: context.l10n.adhkarBack,
      saveText: context.l10n.save,
      saveEnabled: saveEnabled,
      onSave: () {
        final body = bodyKey.currentState;
        if (body != null) unawaited(body.submit());
      },
      onClose: () {
        final body = bodyKey.currentState;
        if (body != null) unawaited(body.requestClose());
      },
      isDismissible: false,
      enableDrag: false,
      body: _ReminderBody(
        cubit: cubit,
        saveEnabled: saveEnabled,
        categoryTitle: categoryTitle,
        key: bodyKey,
      ),
    );
  }

  /// The first sheet, shown while a platform permission is missing: guidance
  /// only, with no Save action in the header. It closes itself as soon as
  /// every permission is in place.
  static Future<void> showGuidance(BuildContext context, ReminderCubit cubit) =>
      AppBottomSheet.show<void>(
        context,
        title: context.l10n.reminderSheetTitle,
        closeTooltip: context.l10n.adhkarBack,
        body: BlocListener<ReminderCubit, ReminderState>(
          bloc: cubit,
          listenWhen: (previous, current) =>
              previous is ReminderReady &&
              previous.blocked &&
              current is ReminderReady &&
              !current.blocked,
          listener: (context, _) => Navigator.of(context).pop(),
          child: BlocBuilder<ReminderCubit, ReminderState>(
            bloc: cubit,
            builder: (context, state) => state is ReminderReady
                ? _GuidanceContent(cubit: cubit, state: state)
                : const AppGap(AppSpacing.s24),
          ),
        ),
      );
}

class _ReminderBody extends StatefulWidget {
  const _ReminderBody({
    required this.cubit,
    required this.saveEnabled,
    required this.categoryTitle,
    super.key,
  });

  final ReminderCubit cubit;
  final ValueNotifier<bool> saveEnabled;
  final String categoryTitle;

  @override
  State<_ReminderBody> createState() => _ReminderBodyState();
}

class _ReminderBodyState extends State<_ReminderBody> {
  late final StreamSubscription<ReminderState> _subscription;
  late final AppLifecycleListener _lifecycle;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _sync(widget.cubit.state);
    _subscription = widget.cubit.stream.listen(_sync);
    // Coming back from the battery/exact-alarm settings re-checks them.
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(widget.cubit.refreshPermissionFlags()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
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
      body: l10n.reminderNotificationBody(widget.categoryTitle),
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
    final discard = await AppDialog.showDiscardConfirm(context);
    if (discard && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        unawaited(requestClose());
      },
      child: BlocBuilder<ReminderCubit, ReminderState>(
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
          ReminderReady() => _ReadyContent(cubit: widget.cubit, state: state),
        },
      ),
    );
  }
}

/// The editable content of a loaded reminder state.
class _ReadyContent extends StatelessWidget {
  const _ReadyContent({required this.cubit, required this.state});

  final ReminderCubit cubit;
  final ReminderReady state;

  @override
  Widget build(BuildContext context) {
    // The first sheet is guidance only; editing unlocks once allowed.
    if (state.blocked) return _GuidanceContent(cubit: cubit, state: state);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.budgetFull)
            ReminderNotice(message: context.l10n.reminderBudgetFull),
          if (state.failure != null)
            ReminderNotice(
              message: state.failure!.message(context.l10n),
              isError: true,
            ),
          for (final (index, draft) in state.drafts.indexed) ...[
            if (index > 0) ...[const AppDivider(), const AppGap(AppSpacing.s8)],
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
            _TimeRow(cubit: cubit, draft: draft),
            const AppGap(AppSpacing.s8),
            _WeekdayChips(cubit: cubit, draft: draft),
            if (draft.saved) ...[
              const AppGap(AppSpacing.s8),
              _ReminderRemoveAction(
                variantKey: draft.variant?.name ?? 'single',
                onRemove: () => unawaited(cubit.remove(draft.variant)),
              ),
            ],
            const AppGap(AppSpacing.s16),
          ],
        ],
      ),
    );
  }
}

/// The guidance-only content of the first sheet (no Save): permission steps,
/// exact alarms, and battery, plus removal of an existing reminder
/// (spec Part 4, lines 107, 112-113).
class _GuidanceContent extends StatefulWidget {
  const _GuidanceContent({required this.cubit, required this.state});

  final ReminderCubit cubit;
  final ReminderReady state;

  @override
  State<_GuidanceContent> createState() => _GuidanceContentState();
}

class _GuidanceContentState extends State<_GuidanceContent> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Returning from a permission or settings dialog re-checks the flags
    // (the battery dialog never pauses the app, so no other signal exists).
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(widget.cubit.refreshPermissionFlags()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final cubit = widget.cubit;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NotificationPermissionContent.fromFlags(
            flags: state.permissionFlags,
            permissionRequested: state.permissionRequested,
            permissionFinalDenial: state.permissionFinalDenial,
            onRequestPermission: () => unawaited(cubit.requestPermission()),
            onOpenSettings: () => unawaited(cubit.openNotificationSettings()),
            onRequestExactAlarms: () => unawaited(cubit.requestExactAlarms()),
            onRequestBatteryExemption: () =>
                unawaited(cubit.requestBatteryExemption()),
          ),
          for (final draft in state.drafts)
            if (draft.saved)
              _ReminderRemoveAction(
                variantKey: draft.variant?.name ?? 'single',
                onRemove: () => unawaited(cubit.remove(draft.variant)),
              ),
        ],
      ),
    );
  }
}

/// One schedule's time row: clock, label + chosen time, picker action.
class _TimeRow extends StatelessWidget {
  const _TimeRow({required this.cubit, required this.draft});

  final ReminderCubit cubit;
  final ReminderDraft draft;

  Future<void> _pickTime(BuildContext context) async {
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
    cubit.setTime(
      draft.variant,
      picked.hour * AppConstants.minutesPerHour + picked.minute,
    );
  }

  @override
  Widget build(BuildContext context) {
    final time = draft.minutesOfDay;
    return AdhkarReminderTimeRow(
      valueText: time == null
          ? context.l10n.reminderNoTime
          : TimeOfDay(
              hour: time ~/ AppConstants.minutesPerHour,
              minute: time % AppConstants.minutesPerHour,
            ).format(context),
      onPickPressed: () => unawaited(_pickTime(context)),
      pickKey: ValueKey(
        'reminder_pick_time_${draft.variant?.name ?? 'single'}',
      ),
    );
  }
}

/// Weekday chips, Saturday-first in 4+3 rows.
class _WeekdayChips extends StatelessWidget {
  const _WeekdayChips({required this.cubit, required this.draft});

  final ReminderCubit cubit;
  final ReminderDraft draft;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        context.l10n.reminderWeekdaysLabel,
        style: AppTextStyles.font12W500Secondary(context),
      ),
      const AppGap(AppSpacing.s4),
      _row(context, AdhkarWeekdays.saturdayFirst.take(4)),
      const AppGap(AppSpacing.s4),
      _row(context, AdhkarWeekdays.saturdayFirst.skip(4)),
    ],
  );

  Widget _row(BuildContext context, Iterable<int> days) => Row(
    children: [
      for (final day in days)
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.s4),
            child: _chip(context, day),
          ),
        ),
    ],
  );

  Widget _chip(BuildContext context, int day) {
    final selected = draft.weekdays.contains(day);
    return AppPressable(
      key: ValueKey('reminder_weekday_${draft.variant?.name ?? 'single'}_$day'),
      onPressed: () => cubit.toggleWeekday(draft.variant, day),
      child: AdhkarBorderedContainer(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
        backgroundColor: selected ? context.colors.surfaceSelected : null,
        borderColor: selected
            ? context.colors.borderBrand
            : context.colors.dividerColor,
        borderRadius: AppRadius.r8,
        child: Text(
          _label(context, day),
          style: selected
              ? AppTextStyles.font12W700Brand(context)
              : AppTextStyles.font12W500Secondary(context),
        ),
      ),
    );
  }

  String _label(BuildContext context, int weekday) => switch (weekday) {
    DateTime.saturday => context.l10n.weekdaySaturday,
    DateTime.sunday => context.l10n.weekdaySunday,
    DateTime.monday => context.l10n.weekdayMonday,
    DateTime.tuesday => context.l10n.weekdayTuesday,
    DateTime.wednesday => context.l10n.weekdayWednesday,
    DateTime.thursday => context.l10n.weekdayThursday,
    _ => context.l10n.weekdayFriday,
  };
}

/// The saved-reminder remove action row, shared by the ready and guidance
/// contents of this sheet.
class _ReminderRemoveAction extends StatelessWidget {
  const _ReminderRemoveAction({
    required this.variantKey,
    required this.onRemove,
  });

  final String variantKey;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      key: ValueKey('reminder_remove_$variantKey'),
      onPressed: onRemove,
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
    );
  }
}

/// Permission or error line under the header, without an extra card
/// (spec line 112).
