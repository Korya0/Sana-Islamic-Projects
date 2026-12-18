import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/reminder_data.dart';
import 'package:sana/features/adhkar/domain/repositories/reminders_repository.dart';

/// In-memory [RemindersRepository] for cubit and widget tests.
final class FakeRemindersRepository implements RemindersRepository {
  FakeRemindersRepository([this.data = const RemindersData()]);

  RemindersData data;

  /// When set, the next [write] fails with it instead of saving.
  Failure? writeFailure;

  @override
  Future<RemindersData> read() async => data;

  @override
  Future<Result<void>> write(RemindersData value) async {
    final failure = writeFailure;
    if (failure != null) return FailureResult<void>(failure);
    data = value;
    return const Success<void>(null);
  }
}
