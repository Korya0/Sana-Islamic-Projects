import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/cubit/theme/theme_cubit.dart';
import 'package:sana/core/cubit/theme/theme_state.dart';
import 'package:sana/core/storage/local_storage.dart';
import 'package:sana/core/storage/storage_keys.dart';

// Cubit shell test (the scaffold ships no HomeCubit to test instead).
void main() {
  group('ThemeCubit', () {
    late InMemoryLocalStorage storage;

    setUp(() => storage = InMemoryLocalStorage());

    test('defaults to system with empty storage', () async {
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);

      await Future<void>.delayed(AppDurations.ms16);

      expect(cubit.state, isA<ThemeSystem>());
      expect(cubit.state.mode, ThemeMode.system);
    });

    test('restores persisted mode', () async {
      await storage.write(StorageKeys.themeMode, ThemeMode.light.name);

      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);
      await Future<void>.delayed(AppDurations.ms16);

      expect(cubit.state, isA<ThemeLight>());
    });

    test('setMode emits and persists through LocalStorage', () async {
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);
      await Future<void>.delayed(AppDurations.ms16);

      await cubit.setMode(ThemeMode.dark);

      expect(cubit.state, isA<ThemeDark>());
      expect(await storage.read(StorageKeys.themeMode), ThemeMode.dark.name);
    });

    test('toggle switches dark to light', () async {
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);
      await Future<void>.delayed(AppDurations.ms16);

      await cubit.setMode(ThemeMode.dark);
      await cubit.toggle();

      expect(cubit.state, isA<ThemeLight>());
    });
  });
}
