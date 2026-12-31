import 'package:get_it/get_it.dart';

import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/quran/domain/use_cases/initialize_quran_use_case.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';

/// Quran feature registrations, called from `initDependencies`.
///
/// The microphone permission service is core infrastructure and is
/// registered with the other core services in `service_locator.dart`.
void setupQuranDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<InitializeQuranUseCase>(
      () => InitializeQuranUseCase(logger: getIt<AppLogger>()),
    )
    ..registerFactory<QuranCubit>(
      () => QuranCubit(initializeQuran: getIt<InitializeQuranUseCase>()),
    );
}
