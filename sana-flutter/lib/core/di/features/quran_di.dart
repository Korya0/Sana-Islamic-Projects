import 'package:get_it/get_it.dart';

import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/services/microphone/microphone_permission_service_impl.dart';
import 'package:sana/core/services/microphone/microphone_platform.dart';
import 'package:sana/core/services/microphone/permission_handler_microphone_platform.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/quran/domain/use_cases/initialize_quran_use_case.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';

/// Quran and microphone permission registrations, called from
/// `initDependencies`.
void setupQuranDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<MicrophonePlatform>(
      PermissionHandlerMicrophonePlatform.new,
    )
    ..registerLazySingleton<MicrophonePermissionService>(
      () => MicrophonePermissionServiceImpl(
        logger: getIt<AppLogger>(),
        platform: getIt<MicrophonePlatform>(),
      ),
    )
    ..registerLazySingleton<InitializeQuranUseCase>(
      () => InitializeQuranUseCase(logger: getIt<AppLogger>()),
    )
    ..registerFactory<QuranCubit>(
      () => QuranCubit(initializeQuran: getIt<InitializeQuranUseCase>()),
    );
}
