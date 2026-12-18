import 'package:get_it/get_it.dart';
import 'package:sana/core/services/location/geolocator_location_platform.dart';
import 'package:sana/core/services/location/location_platform.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/services/location/location_service_impl.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/qibla/data/data_sources/compass_local_data_source.dart';
import 'package:sana/features/qibla/data/data_sources/compass_local_data_source_impl.dart';
import 'package:sana/features/qibla/data/data_sources/location_local_data_source.dart';
import 'package:sana/features/qibla/data/data_sources/location_local_data_source_impl.dart';
import 'package:sana/features/qibla/data/repositories/qibla_repository_impl.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_cubit.dart';

/// Qibla & shared Location registrations, called from `initDependencies`.
void setupQiblaDependencies(GetIt getIt) {
  if (!getIt.isRegistered<LocationPlatform>()) {
    getIt.registerLazySingleton<LocationPlatform>(
      GeolocatorLocationPlatform.new,
    );
  }
  if (!getIt.isRegistered<LocationService>()) {
    getIt.registerLazySingleton<LocationService>(
      () => LocationServiceImpl(
        logger: getIt<AppLogger>(),
        platform: getIt<LocationPlatform>(),
      ),
    );
  }

  getIt
    ..registerLazySingleton<CompassLocalDataSource>(
      () => CompassLocalDataSourceImpl(logger: getIt<AppLogger>()),
    )
    ..registerLazySingleton<LocationLocalDataSource>(
      () => LocationLocalDataSourceImpl(getIt<LocationService>()),
    )
    ..registerLazySingleton<QiblaRepository>(
      () => QiblaRepositoryImpl(
        compassDataSource: getIt<CompassLocalDataSource>(),
        locationDataSource: getIt<LocationLocalDataSource>(),
        locationService: getIt<LocationService>(),
        logger: getIt<AppLogger>(),
      ),
    )
    ..registerFactory<QiblaCubit>(
      () => QiblaCubit(
        repository: getIt<QiblaRepository>(),
        logger: getIt<AppLogger>(),
      ),
    );
}
