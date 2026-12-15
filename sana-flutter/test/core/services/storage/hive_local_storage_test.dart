import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/core/services/storage/hive_local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';

void main() {
  group('HiveLocalStorage', () {
    late Directory tempDir;
    late Box<String> box;
    late _RecordingLogger logger;
    late HiveLocalStorage storage;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('hive_storage_test_');
      Hive.init(tempDir.path);
      box = await Hive.openBox<String>(StorageKeys.hiveBoxName);
      logger = _RecordingLogger();
      storage = HiveLocalStorage(box, logger);
    });

    tearDown(() async {
      await Hive.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('write then read returns the value, delete removes it', () async {
      await storage.write(StorageKeys.themeMode, 'dark');

      expect(await storage.read(StorageKeys.themeMode), 'dark');

      await storage.delete(StorageKeys.themeMode);

      expect(await storage.read(StorageKeys.themeMode), isNull);
      expect(logger.warnings, isEmpty);
    });

    test('read failure logs a warning and returns null', () async {
      await box.close();

      expect(await storage.read(StorageKeys.themeMode), isNull);
      expect(logger.warnings, hasLength(1));
      expect(logger.warnings.single.message, 'HiveLocalStorage: read failed');
      expect(logger.warnings.single.error, isNotNull);
      expect(logger.warnings.single.stackTrace, isNotNull);
    });

    test('write failure logs a warning and does not throw', () async {
      await box.close();

      await expectLater(
        storage.write(StorageKeys.themeMode, 'dark'),
        completes,
      );
      expect(logger.warnings, hasLength(1));
      expect(logger.warnings.single.message, 'HiveLocalStorage: write failed');
      expect(logger.warnings.single.error, isNotNull);
      expect(logger.warnings.single.stackTrace, isNotNull);
    });

    test('delete failure logs a warning and does not throw', () async {
      await box.close();

      await expectLater(storage.delete(StorageKeys.themeMode), completes);
      expect(logger.warnings, hasLength(1));
      expect(logger.warnings.single.message, 'HiveLocalStorage: delete failed');
      expect(logger.warnings.single.error, isNotNull);
      expect(logger.warnings.single.stackTrace, isNotNull);
    });
  });
}

class _Warning {
  const _Warning(this.message, this.error, this.stackTrace);

  final String message;
  final Object? error;
  final StackTrace? stackTrace;
}

class _RecordingLogger extends AppLogger {
  final List<_Warning> warnings = [];

  @override
  void warning(String message, {Object? error, StackTrace? stackTrace}) {
    warnings.add(_Warning(message, error, stackTrace));
  }
}
