import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/cubit/theme/theme_cubit.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';

// Cubit shell test (the scaffold ships no HomeCubit to test instead).
void main() {
  group('ThemeCubit', () {
    late InMemoryLocalStorage storage;

    setUp(() => storage = InMemoryLocalStorage());

    test('defaults to system with empty storage', () async {
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);

      await pumpEventQueue();

      expect(cubit.state, ThemeMode.system);
    });

    test('restores persisted mode', () async {
      await storage.write(StorageKeys.themeMode, ThemeMode.light.name);

      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);
      await pumpEventQueue();

      expect(cubit.state, ThemeMode.light);
    });

    test('restores system when persisted value is unknown', () async {
      await storage.write(StorageKeys.themeMode, 'neon');

      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);
      await pumpEventQueue();

      expect(cubit.state, ThemeMode.system);
    });

    test('setMode emits and persists through LocalStorage', () async {
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);
      await pumpEventQueue();

      await cubit.setMode(ThemeMode.dark);

      expect(cubit.state, ThemeMode.dark);
      expect(await storage.read(StorageKeys.themeMode), ThemeMode.dark.name);
    });

    test('toggle switches dark to light', () async {
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);
      await pumpEventQueue();

      await cubit.setMode(ThemeMode.dark);
      await cubit.toggle();

      expect(cubit.state, ThemeMode.light);
    });

    test('toggle switches light to dark', () async {
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);
      await pumpEventQueue();

      await cubit.setMode(ThemeMode.light);
      await cubit.toggle();

      expect(cubit.state, ThemeMode.dark);
    });

    test('toggle switches system to dark', () async {
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);
      await pumpEventQueue();

      await cubit.toggle();

      expect(cubit.state, ThemeMode.dark);
    });

    test('keeps system default when storage read fails', () async {
      final cubit = ThemeCubit(_ThrowingLocalStorage());
      addTearDown(cubit.close);
      await pumpEventQueue();

      expect(cubit.state, ThemeMode.system);
    });

    test('keeps emitted state when storage write fails', () async {
      final cubit = ThemeCubit(_ThrowingLocalStorage());
      addTearDown(cubit.close);
      await pumpEventQueue();

      await cubit.setMode(ThemeMode.dark);

      expect(cubit.state, ThemeMode.dark);
    });

    test('does not emit after close during restore', () async {
      await storage.write(StorageKeys.themeMode, ThemeMode.light.name);

      final cubit = ThemeCubit(storage);
      await cubit.close();
      await pumpEventQueue();

      expect(cubit.state, ThemeMode.system);
    });

    test('setMode after close is a no-op', () async {
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);
      await pumpEventQueue();
      await cubit.close();

      await cubit.setMode(ThemeMode.dark);

      expect(cubit.state, ThemeMode.system);
    });
  });
}

class _ThrowingLocalStorage implements LocalStorage {
  @override
  Future<String?> read(String key) => Future<String?>.error(StateError('read'));

  @override
  Future<void> write(String key, String value) =>
      Future<void>.error(StateError('write'));

  @override
  Future<void> delete(String key) async {}
}
