import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';

/// Saved tasbeeh data (spec Part 2), persisted locally.
///
/// The read never fails from the caller's point of view (defaults on
/// unreadable data, like the reading settings); writes return a [Result].
abstract interface class TasbeehRepository {
  Future<SavedTasbeeh> read();

  Future<Result<void>> write(SavedTasbeeh saved);
}
