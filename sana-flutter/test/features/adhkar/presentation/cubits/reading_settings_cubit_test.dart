import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/data/repositories/fake_adhkar_settings_repository.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_state.dart';

void main() {
  const saved = ReadingSettings(
    fontSizeStep: 3,
    hapticsEnabled: false,
    volumeCountingEnabled: true,
  );

  test('load emits the stored settings', () async {
    final cubit = ReadingSettingsCubit(
      FakeAdhkarSettingsRepository(initialSettings: saved),
    );
    addTearDown(cubit.close);

    await cubit.load();

    expect((cubit.state as ReadingSettingsLoaded).settings, saved);
  });

  test('update persists and applies on success', () async {
    final repository = FakeAdhkarSettingsRepository(initialSettings: saved);
    final cubit = ReadingSettingsCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();

    final updated = saved.copyWith(fontSizeStep: 0);
    final result = await cubit.update(updated);

    expect(result, isA<Success<void>>());
    expect(repository.lastWritten, updated);
    expect((cubit.state as ReadingSettingsLoaded).settings, updated);
  });

  test('update keeps the state when writing fails', () async {
    final repository = FakeAdhkarSettingsRepository(
      initialSettings: saved,
      writeFailure: const UnknownFailure(),
    );
    final cubit = ReadingSettingsCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();

    final result = await cubit.update(saved.copyWith(hapticsEnabled: true));

    expect(result, isA<FailureResult<void>>());
    expect((cubit.state as ReadingSettingsLoaded).settings, saved);
  });
}
