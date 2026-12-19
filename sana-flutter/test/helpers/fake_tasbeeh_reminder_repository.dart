import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_reminder_repository.dart';

/// In-memory reminder settings for cubit/widget tests.
final class FakeTasbeehReminderRepository implements TasbeehReminderRepository {
  FakeTasbeehReminderRepository({
    this.saved = const TasbeehReminderSettings(),
    this.writeFailure,
  });

  TasbeehReminderSettings saved;
  Failure? writeFailure;
  int writeCalls = 0;

  @override
  Future<TasbeehReminderSettings> read() async => saved;

  @override
  Future<Result<void>> write(TasbeehReminderSettings settings) async {
    writeCalls++;
    final failure = writeFailure;
    if (failure != null) return FailureResult<void>(failure);
    saved = settings;
    return const Success<void>(null);
  }
}
