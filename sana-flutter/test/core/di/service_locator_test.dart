import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:sana/core/cubit/theme/theme_cubit.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/error/error_reporter.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/core/services/storage/hive_local_storage.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('initDependencies', () {
    tearDown(() async {
      await getIt.reset();
    });

    test(
      'registers every core dependency even when Hive is unavailable',
      () async {
        await initDependencies();

        expect(getIt.isRegistered<AppLogger>(), isTrue);
        expect(getIt.isRegistered<ErrorReporter>(), isTrue);
        expect(getIt.isRegistered<LocalStorage>(), isTrue);
        expect(getIt.isRegistered<ThemeCubit>(), isTrue);
        expect(getIt<AppLogger>(), isA<AppLogger>());
        expect(getIt<ErrorReporter>(), isA<ErrorReporter>());
        // path_provider has no implementation in this test environment,
        // so Hive.initFlutter fails and the in-memory fallback is used.
        expect(getIt<LocalStorage>(), isA<InMemoryLocalStorage>());
      },
    );

    test(
      'registers HiveLocalStorage when Hive initialization succeeds',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'hive_init_test_',
        );
        const channel = MethodChannel('plugins.flutter.io/path_provider');
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'getApplicationDocumentsDirectory':
            case 'getApplicationSupportDirectory':
              return tempDir.path;
            default:
              throw MissingPluginException('no mock for ${call.method}');
          }
        });

        try {
          await initDependencies();

          expect(
            getIt<LocalStorage>(),
            isA<HiveLocalStorage>(),
            reason: 'successful Hive init registers the Hive-backed storage',
          );
          await getIt<LocalStorage>().write(StorageKeys.themeMode, 'dark');
          expect(
            await getIt<LocalStorage>().read(StorageKeys.themeMode),
            'dark',
          );
        } finally {
          messenger.setMockMethodCallHandler(channel, null);
          await Hive.close();
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        }
      },
    );

    test('is idempotent: a second call does not re-register', () async {
      await initDependencies();
      final storageBefore = getIt<LocalStorage>();

      await initDependencies();

      expect(identical(storageBefore, getIt<LocalStorage>()), isTrue);
      final cubit = getIt<ThemeCubit>();
      addTearDown(cubit.close);
      expect(cubit, isA<ThemeCubit>());
      // registerFactory: each resolution creates a fresh cubit instance.
      final anotherCubit = getIt<ThemeCubit>();
      addTearDown(anotherCubit.close);
      expect(identical(cubit, anotherCubit), isFalse);
    });
  });
}
