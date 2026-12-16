import 'package:flutter/services.dart' show rootBundle;
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:sana/core/cubit/theme/theme_cubit.dart';
import 'package:sana/core/error/error_reporter.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/core/services/storage/hive_local_storage.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/features/adhkar/data/data_sources/bundled_adhkar_data_source.dart';
import 'package:sana/features/adhkar/data/repositories/adhkar_repository_impl.dart';
import 'package:sana/features/adhkar/data/repositories/adhkar_settings_repository_impl.dart';
import 'package:sana/features/adhkar/data/services/just_audio_adhkar_player.dart';
import 'package:sana/features/adhkar/data/services/volume_buttons_channel_service.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_settings_repository.dart';
import 'package:sana/features/adhkar/domain/services/adhkar_audio_player.dart';
import 'package:sana/features/adhkar/domain/services/volume_buttons_service.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';

final GetIt getIt = GetIt.instance;

Future<void> initDependencies() async {
  if (getIt.isRegistered<AppLogger>()) return;
  getIt
    ..registerLazySingleton<AppLogger>(AppLogger.new)
    ..registerLazySingleton<ErrorReporter>(
      () => ErrorReporter(getIt<AppLogger>()),
    );
  try {
    await Hive.initFlutter();
    final box = await Hive.openBox<String>(StorageKeys.hiveBoxName);
    getIt.registerSingleton<LocalStorage>(
      HiveLocalStorage(box, getIt<AppLogger>()),
    );
  } on Object catch (error, stackTrace) {
    getIt<AppLogger>().error(
      'ServiceLocator: Hive initialization failed',
      error: error,
      stackTrace: stackTrace,
    );
    getIt.registerSingleton<LocalStorage>(InMemoryLocalStorage());
  }
  getIt.registerFactory<ThemeCubit>(() => ThemeCubit(getIt<LocalStorage>()));
  getIt
    ..registerLazySingleton<AdhkarAudioPlayer>(JustAudioAdhkarPlayer.new)
    ..registerLazySingleton<VolumeButtonsService>(
      VolumeButtonsChannelService.new,
    )
    ..registerLazySingleton<BundledAzkarDataSource>(
      () => BundledAzkarDataSource(bundle: rootBundle),
    )
    ..registerLazySingleton<AdhkarRepository>(
      () => AdhkarRepositoryImpl(
        getIt<BundledAzkarDataSource>(),
        logger: getIt<AppLogger>(),
      ),
    )
    ..registerLazySingleton<AdhkarSettingsRepository>(
      () => AdhkarSettingsRepositoryImpl(
        getIt<LocalStorage>(),
        logger: getIt<AppLogger>(),
      ),
    );
  getIt.registerFactory<CategoriesCubit>(
    () => CategoriesCubit(getIt<AdhkarRepository>()),
  );
  // LocaleCubit and per-feature registrars are added only when confirmed.
}
