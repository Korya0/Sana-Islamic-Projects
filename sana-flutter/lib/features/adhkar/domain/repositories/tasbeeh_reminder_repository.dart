import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';

/// Persists the single tasbih daily-reminder record.
abstract interface class TasbeehReminderRepository {
  /// Never fails from the caller's point of view: corrupt or missing data
  /// returns the defaults.
  Future<TasbeehReminderSettings> read();

  Future<Result<void>> write(TasbeehReminderSettings settings);
}
