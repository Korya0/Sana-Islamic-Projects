import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._storage) : super(ThemeMode.system) {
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
      emit(mode);
    } catch (_) {
      // System default when persistence is unavailable.
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    if (isClosed) return;
    emit(mode);
    try {
      await _storage.write(StorageKeys.themeMode, mode.name);
    } catch (_) {
      // State already updated; persistence is best-effort.
    }
  }

  Future<void> toggle() =>
      setMode(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
}
