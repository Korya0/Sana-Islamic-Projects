import 'package:sana/core/error/failure.dart';
import 'package:sana/core/services/notifications/notification_permission_flags.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';

/// State of the tasbih daily reminder (spec Part 5).
sealed class TasbeehReminderState {
  const TasbeehReminderState();
}

final class TasbeehReminderLoading extends TasbeehReminderState {
  const TasbeehReminderLoading();
}

final class TasbeehReminderReady extends TasbeehReminderState {
  const TasbeehReminderReady({
    required this.settings,
    this.permissionGranted = true,
    this.permissionRequested = false,
    this.permissionFinalDenial = false,
    this.exactAlarmsAvailable = true,
    this.batteryExempt = true,
    this.isSaving = false,
    this.failure,
  });

  final TasbeehReminderSettings settings;
  final bool permissionGranted;
  final bool permissionRequested;
  final bool permissionFinalDenial;
  final bool exactAlarmsAvailable;
  final bool batteryExempt;
  final bool isSaving;
  final Failure? failure;

  /// The three platform permission flags as one record.
  NotificationPermissionFlags get permissionFlags => (
    permissionGranted: permissionGranted,
    exactAlarmsAvailable: exactAlarmsAvailable,
    batteryExempt: batteryExempt,
  );

  /// All three platform preconditions (notifications, exact alarms, battery
  /// optimization exemption) are required before scheduling.
  bool get blocked =>
      !permissionGranted || !exactAlarmsAvailable || !batteryExempt;

  bool get needsGuidance => blocked;

  TasbeehReminderReady copyWith({
    TasbeehReminderSettings? settings,
    bool? permissionGranted,
    bool? permissionRequested,
    bool? permissionFinalDenial,
    bool? exactAlarmsAvailable,
    bool? batteryExempt,
    bool? isSaving,
    Failure? Function()? failure,
  }) => TasbeehReminderReady(
    settings: settings ?? this.settings,
    permissionGranted: permissionGranted ?? this.permissionGranted,
    permissionRequested: permissionRequested ?? this.permissionRequested,
    permissionFinalDenial: permissionFinalDenial ?? this.permissionFinalDenial,
    exactAlarmsAvailable: exactAlarmsAvailable ?? this.exactAlarmsAvailable,
    batteryExempt: batteryExempt ?? this.batteryExempt,
    isSaving: isSaving ?? this.isSaving,
    failure: failure == null ? this.failure : failure(),
  );
}
