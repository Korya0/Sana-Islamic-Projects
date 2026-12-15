import 'package:hive_flutter/hive_flutter.dart';

import 'package:sana/core/utils/logging/app_logger.dart';

import 'local_storage.dart';

// Real persistence for the scaffold (theme/locale survive restarts).
class HiveLocalStorage implements LocalStorage {
  HiveLocalStorage(this._box, this._logger);

  final Box<String> _box;
  final AppLogger _logger;

  @override
  Future<String?> read(String key) async {
    try {
      return _box.get(key);
    } on Object catch (error, stackTrace) {
      _logger.warning(
        'HiveLocalStorage: read failed',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      await _box.put(key, value);
    } on Object catch (error, stackTrace) {
      _logger.warning(
        'HiveLocalStorage: write failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> delete(String key) async {
    try {
      await _box.delete(key);
    } on Object catch (error, stackTrace) {
      _logger.warning(
        'HiveLocalStorage: delete failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
