import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_repository.dart';

/// In-memory fake for tasbeeh cubit and widget tests.
final class FakeTasbeehRepository implements TasbeehRepository {
  FakeTasbeehRepository({
    this._saved = const SavedTasbeeh(),
    this.writeFailure,
  });

  SavedTasbeeh _saved;
  Failure? writeFailure;
  int writeCalls = 0;

  SavedTasbeeh get saved => _saved;

  @override
  Future<SavedTasbeeh> read() async => _saved;

  @override
  Future<Result<void>> write(SavedTasbeeh saved) async {
    writeCalls++;
    final failure = writeFailure;
    if (failure != null) return FailureResult(failure);
    _saved = saved;
    return const Success<void>(null);
  }
}
