import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/storage/local_storage.dart';
import 'package:sana/core/storage/storage_keys.dart';

import 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(this._storage) : super(const ThemeSystem()) {
    _restore();
  }

  final LocalStorage _storage;

  Future<void> _restore() async {
    try {
      final saved = await _storage.read(StorageKeys.themeMode);
      if (saved == null || isClosed) return;
      final mode = ThemeMode.values.firstWhere(
        (value) => value.name == saved,
        orElse: () => ThemeMode.system,
      );
      emit(_stateForMode(mode));
    } catch (_) {
      // System default when persistence is unavailable.
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    if (isClosed) return;
    emit(_stateForMode(mode));
    try {
      await _storage.write(StorageKeys.themeMode, mode.name);
    } catch (_) {
      // State already updated; persistence is best-effort.
    }
  }

  Future<void> toggle() =>
      setMode(state.mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);

  static ThemeState _stateForMode(ThemeMode mode) => switch (mode) {
    ThemeMode.light => const ThemeLight(),
    ThemeMode.dark => const ThemeDark(),
    ThemeMode.system => const ThemeSystem(),
  };
}
