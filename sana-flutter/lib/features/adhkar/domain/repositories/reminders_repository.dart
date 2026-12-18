import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/reminder_data.dart';

/// Persistence of the reminder records (spec Part 4).
abstract interface class RemindersRepository {
  /// The saved payload; empty defaults when nothing (or garbage) is stored.
  Future<RemindersData> read();

  Future<Result<void>> write(RemindersData data);
}
