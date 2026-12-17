import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_settings_repository.dart';

/// In-memory fake for tests (settings sheets, cubits).
final class FakeAdhkarSettingsRepository implements AdhkarSettingsRepository {
  FakeAdhkarSettingsRepository({
    ReadingSettings initialSettings = const ReadingSettings.defaults(),
    this.writeFailure,
  }) : _settings = initialSettings;

  final Failure? writeFailure;

  ReadingSettings _settings;
  ReadingSettings? lastWritten;
  int writeCalls = 0;

  @override
  Future<ReadingSettings> readSettings() async => _settings;

  @override
  Future<Result<void>> writeSettings(ReadingSettings settings) async {
    writeCalls++;
    final failure = writeFailure;
    if (failure != null) return FailureResult(failure);
    _settings = settings;
    lastWritten = settings;
    return const Success<void>(null);
  }
}
