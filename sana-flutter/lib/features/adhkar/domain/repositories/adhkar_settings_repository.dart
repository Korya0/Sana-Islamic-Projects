import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';

/// Persistence for the shared reading settings (spec Parts 1 and 5).
abstract interface class AdhkarSettingsRepository {
  /// Current settings. Unreadable or partly corrupted stored data falls
  /// back to [ReadingSettings.defaults] without destroying the payload.
  Future<ReadingSettings> readSettings();

  Future<Result<void>> writeSettings(ReadingSettings settings);
}
