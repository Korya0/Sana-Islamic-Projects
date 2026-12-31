import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/cubit/theme/theme_cubit.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/error/error_reporter.dart';
import 'package:sana/core/services/app_settings/app_settings_service.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/services/microphone/microphone_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/data_sources/bundled_adhkar_data_source.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_settings_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/custom_azkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/favorites_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/reminders_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_reminder_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_repository.dart';
import 'package:sana/features/adhkar/domain/services/volume_buttons_service.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/editor/category_editor_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reminder/reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/names_of_allah/data/data_sources/names_of_allah_local_data_source.dart';
import 'package:sana/features/names_of_allah/data/repositories/names_of_allah_repository.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/qibla/data/data_sources/compass_local_data_source.dart';
import 'package:sana/features/qibla/data/data_sources/location_local_data_source.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_cubit.dart';
import 'package:sana/features/quran/domain/use_cases/initialize_quran_use_case.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';

/// Composition-root smoke test.
///
/// GetIt registrations are lazy, so a missing constructor dependency compiles
/// cleanly and only throws the first time the type is resolved. This test
/// resolves every registered service/data source/repository and constructs
/// every cubit, proving the whole graph wires together. Cubits are closed
/// immediately afterwards; no `load()`/`initialize()` is called, so no asset
/// or platform-channel work starts.
///
/// Uses a plain [test] (not `testWidgets`): [initDependencies] performs real
/// async Hive/path-provider I/O, which deadlocks inside the widget tester's
/// fake-async zone. The binding is still initialized so cubits that register
/// a [WidgetsBindingObserver] (e.g. QiblaCubit) can construct and close.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    await getIt.reset();
  });

  test(
    'every registered dependency resolves and every cubit constructs',
    () async {
      await initDependencies();
      // Flush the fire-and-forget ThemeCubit storage restore.
      await pumpEventQueue();

      // Core infrastructure. Resolving throws if a registration is missing.
      final core = <Object>[
        getIt<AppLogger>(),
        getIt<ErrorReporter>(),
        getIt<LocalStorage>(),
        getIt<AppSettingsService>(),
        getIt<LocationService>(),
        getIt<NotificationService>(),
        getIt<MicrophonePlatform>(),
        getIt<MicrophonePermissionService>(),
      ];
      expect(core, everyElement(isNotNull));

      // Adhkar feature graph.
      final adhkar = <Object>[
        getIt<VolumeButtonsService>(),
        getIt<BundledAzkarDataSource>(),
        getIt<AdhkarRepository>(),
        getIt<AdhkarSettingsRepository>(),
        getIt<CustomAzkarRepository>(),
        getIt<FavoritesRepository>(),
        getIt<TasbeehRepository>(),
        getIt<TasbeehReminderRepository>(),
        getIt<RemindersRepository>(),
      ];
      expect(adhkar, everyElement(isNotNull));

      // Qibla feature graph.
      final qibla = <Object>[
        getIt<CompassLocalDataSource>(),
        getIt<LocationLocalDataSource>(),
        getIt<QiblaRepository>(),
      ];
      expect(qibla, everyElement(isNotNull));

      // Names of Allah feature graph.
      final names = <Object>[
        getIt<NamesOfAllahLocalDataSource>(),
        getIt<NamesOfAllahRepository>(),
      ];
      expect(names, everyElement(isNotNull));

      // Quran feature graph.
      final quran = <Object>[getIt<InitializeQuranUseCase>()];
      expect(quran, everyElement(isNotNull));

      // Every cubit is a factory: construct one of each and close it.
      final cubits = <Cubit<dynamic>>[
        getIt<ThemeCubit>(),
        getIt<CategoriesCubit>(),
        getIt<ReadingSettingsCubit>(),
        getIt<ReaderCubit>(),
        getIt<CategoryEditorCubit>(),
        getIt<TasbeehCubit>(),
        getIt<TasbeehReminderCubit>(),
        getIt<ReminderCubit>(),
        getIt<QiblaCubit>(),
        getIt<NamesOfAllahCubit>(),
        getIt<QuranCubit>(),
      ];
      expect(cubits, hasLength(11));

      await Future.wait(cubits.map((cubit) => cubit.close()));
      await pumpEventQueue();
    },
  );
}
