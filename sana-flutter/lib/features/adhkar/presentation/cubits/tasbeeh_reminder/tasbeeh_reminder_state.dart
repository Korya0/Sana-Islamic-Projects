import 'package:sana/core/error/failure.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';
import 'package:sana/features/adhkar/presentation/cubits/shared/notification_permission_flags.dart';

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

  /// The notification permission is the only hard precondition; exact alarms
  /// and battery are shown as guidance.
  bool get blocked => !permissionGranted;

  bool get needsGuidance =>
      !permissionGranted || !exactAlarmsAvailable || !batteryExempt;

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
