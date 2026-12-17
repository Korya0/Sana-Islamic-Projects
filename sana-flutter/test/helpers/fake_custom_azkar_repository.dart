import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';
import 'package:sana/features/adhkar/domain/repositories/custom_azkar_repository.dart';

/// In-memory fake for custom azkar cubit and widget tests.
final class FakeCustomAzkarRepository implements CustomAzkarRepository {
  FakeCustomAzkarRepository({
    this._saved = const CustomAzkarData(),
    this.writeFailure,
  });

  CustomAzkarData _saved;
  Failure? writeFailure;
  int writeCalls = 0;

  CustomAzkarData get saved => _saved;

  @override
  Future<CustomAzkarData> read() async => _saved;

  @override
  Future<Result<void>> write(CustomAzkarData data) async {
    writeCalls++;
    final failure = writeFailure;
    if (failure != null) return FailureResult(failure);
    _saved = data;
    return const Success<void>(null);
  }
}
