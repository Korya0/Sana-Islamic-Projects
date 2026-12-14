import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:sana/core/cubit/theme/theme_cubit.dart';
import 'package:sana/core/error/error_reporter.dart';
import 'package:sana/core/logging/app_logger.dart';
import 'package:sana/core/storage/hive_local_storage.dart';
import 'package:sana/core/storage/local_storage.dart';
import 'package:sana/core/storage/storage_keys.dart';

final GetIt getIt = GetIt.instance;

Future<void> initDependencies() async {
  if (getIt.isRegistered<AppLogger>()) return;
  await Hive.initFlutter();
  final box = await Hive.openBox<String>(StorageKeys.hiveBoxName);
  getIt
    ..registerLazySingleton<AppLogger>(AppLogger.new)
    ..registerLazySingleton<ErrorReporter>(
      () => ErrorReporter(getIt<AppLogger>()),
    )
    ..registerSingleton<LocalStorage>(HiveLocalStorage(box))
    ..registerFactory<ThemeCubit>(() => ThemeCubit(getIt<LocalStorage>()));
  // LocaleCubit: register only when >1 locale ships and manual switching confirmed.
  // Per-feature: register<Feature>Dependencies() with Cubit factories.
}
