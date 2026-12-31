import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:sana/core/cubit/theme/theme_cubit.dart';
import 'package:sana/core/di/features/adhkar_di.dart';
import 'package:sana/core/di/features/names_of_allah_di.dart';
import 'package:sana/core/di/features/qibla_di.dart';
import 'package:sana/core/di/features/quran_di.dart';
import 'package:sana/core/error/error_reporter.dart';
import 'package:sana/core/services/location/geolocator_location_platform.dart';
import 'package:sana/core/services/location/location_platform.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/services/location/location_service_impl.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/services/microphone/microphone_permission_service_impl.dart';
import 'package:sana/core/services/microphone/microphone_platform.dart';
import 'package:sana/core/services/microphone/permission_handler_microphone_platform.dart';
import 'package:sana/core/services/notifications/local_notification_service.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/storage/hive_local_storage.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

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
  getIt
    ..registerLazySingleton<LocationPlatform>(GeolocatorLocationPlatform.new)
    ..registerLazySingleton<LocationService>(
      () => LocationServiceImpl(
        logger: getIt<AppLogger>(),
        platform: getIt<LocationPlatform>(),
      ),
    )
    ..registerLazySingleton<NotificationService>(
      () => LocalNotificationService(FlutterLocalNotificationsPlugin()),
    )
    ..registerLazySingleton<MicrophonePlatform>(
      PermissionHandlerMicrophonePlatform.new,
    )
    ..registerLazySingleton<MicrophonePermissionService>(
      () => MicrophonePermissionServiceImpl(
        logger: getIt<AppLogger>(),
        platform: getIt<MicrophonePlatform>(),
      ),
    );
  getIt.registerFactory<ThemeCubit>(() => ThemeCubit(getIt<LocalStorage>()));
  setupAdhkarDependencies(getIt);
  setupQiblaDependencies(getIt);
  setupNamesOfAllahDependencies(getIt);
  setupQuranDependencies(getIt);
}
