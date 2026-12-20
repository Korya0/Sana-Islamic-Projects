import 'package:sana/core/error/failure.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_weekdays.dart';
import 'package:sana/features/adhkar/domain/entities/reminder_data.dart';
import 'package:sana/features/adhkar/domain/validators/reminders_validators.dart';
import 'package:sana/features/adhkar/presentation/cubits/shared/notification_permission_flags.dart';

/// One editable schedule row in the reminder sheet (one per variant: the
/// single row, or morning and evening for the combined category).
class ReminderDraft {
  const ReminderDraft({
    required this.variant,
    this.minutesOfDay,
    this.weekdays = AdhkarWeekdays.all,
    this.notificationId,
  });

  final ReminderVariant? variant;

  /// Minutes from midnight; null until the user picks a time.
  final int? minutesOfDay;

  final Set<int> weekdays;

  /// Base id of an existing record; null when the row is new.
  final int? notificationId;

  bool get saved => notificationId != null;

  bool get hasTime => minutesOfDay != null;

  ReminderDraft copyWith({int? minutesOfDay, Set<int>? weekdays}) =>
      ReminderDraft(
        variant: variant,
        minutesOfDay: minutesOfDay ?? this.minutesOfDay,
        weekdays: weekdays ?? this.weekdays,
        notificationId: notificationId,
      );
}

/// State of the reminder sheet (spec Part 4).
sealed class ReminderState {
  const ReminderState();
}

final class ReminderLoading extends ReminderState {
  const ReminderLoading();
}

final class ReminderFailed extends ReminderState {
  const ReminderFailed(this.failure);

  final Failure failure;
}

final class ReminderReady extends ReminderState {
  const ReminderReady({
    required this.categoryKey,
    required this.drafts,
    required this.initial,
    this.permissionGranted = true,
    this.exactAlarmsAvailable = true,
    this.batteryExempt = true,
    this.isSaving = false,
    this.permissionRequested = false,
    this.permissionFinalDenial = false,
    this.budgetFull = false,
    this.failure,
  });

  final String categoryKey;
  final List<ReminderDraft> drafts;

  /// Loaded snapshot, used for "changed" detection.
  final List<ReminderDraft> initial;

  final bool permissionGranted;
  final bool exactAlarmsAvailable;
  final bool batteryExempt;
  final bool isSaving;

  /// The notification prompt was already shown at least once.
  final bool permissionRequested;

  /// The system refuses to ask again; the user must allow it in settings.
  final bool permissionFinalDenial;

  /// Five categories already hold reminders and this one holds none
  /// (spec Part 4, line 106).
  final bool budgetFull;

  /// Last failed action, shown inside the sheet.
  final Failure? failure;

  /// The three platform permission flags as one record.
  NotificationPermissionFlags get permissionFlags => (
    permissionGranted: permissionGranted,
    exactAlarmsAvailable: exactAlarmsAvailable,
    batteryExempt: batteryExempt,
  );

  ReminderDraft draftFor(ReminderVariant? variant) =>
      drafts.firstWhere((draft) => draft.variant == variant);

  bool _differs(ReminderDraft draft) {
    final before = initial.firstWhere(
      (each) => each.variant == draft.variant,
      orElse: () => ReminderDraft(variant: draft.variant),
    );
    return draft.hasTime != before.hasTime ||
        draft.minutesOfDay != before.minutesOfDay ||
        draft.weekdays.length != before.weekdays.length ||
        !draft.weekdays.containsAll(before.weekdays);
  }

  /// A platform precondition is missing: the sheet shows guidance only.
  bool get blocked =>
      !permissionGranted || !exactAlarmsAvailable || !batteryExempt;

  /// At least one draft differs from the loaded snapshot.
  bool get isDirty => drafts.any(_differs);

  /// Enabled only when a time is chosen, every chosen row is valid, and
  /// something changed from the loaded values.
  bool get canSave {
    if (isSaving || budgetFull || blocked) return false;
    final timed = [
      for (final draft in drafts)
        if (draft.hasTime) draft,
    ];
    if (timed.isEmpty) return false;
    if (!timed.every(
      (draft) => RemindersValidators.isValidWeekdays(draft.weekdays),
    )) {
      return false;
    }
    return isDirty;
  }

  ReminderReady copyWith({
    List<ReminderDraft>? drafts,
    List<ReminderDraft>? initial,
    bool? permissionGranted,
    bool? exactAlarmsAvailable,
    bool? batteryExempt,
    bool? isSaving,
    bool? permissionRequested,
    bool? permissionFinalDenial,
    bool? budgetFull,
    Failure? failure,
  }) => ReminderReady(
    categoryKey: categoryKey,
    drafts: drafts ?? this.drafts,
    initial: initial ?? this.initial,
    permissionGranted: permissionGranted ?? this.permissionGranted,
    exactAlarmsAvailable: exactAlarmsAvailable ?? this.exactAlarmsAvailable,
    batteryExempt: batteryExempt ?? this.batteryExempt,
    isSaving: isSaving ?? this.isSaving,
    permissionRequested: permissionRequested ?? this.permissionRequested,
    permissionFinalDenial: permissionFinalDenial ?? this.permissionFinalDenial,
    budgetFull: budgetFull ?? this.budgetFull,
    failure: failure,
  );
}
