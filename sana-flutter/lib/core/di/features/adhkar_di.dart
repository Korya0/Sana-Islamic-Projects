import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:get_it/get_it.dart';

import 'package:sana/core/services/notifications/local_notification_service.dart';
import 'package:sana/core/services/notifications/notification_service.dart';

import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/data_sources/bundled_adhkar_data_source.dart';
import 'package:sana/features/adhkar/data/repositories/adhkar_repository_impl.dart';
import 'package:sana/features/adhkar/data/repositories/adhkar_settings_repository_impl.dart';
import 'package:sana/features/adhkar/data/repositories/custom_azkar_repository_impl.dart';
import 'package:sana/features/adhkar/data/repositories/favorites_repository_impl.dart';
import 'package:sana/features/adhkar/data/repositories/reminders_repository_impl.dart';
import 'package:sana/features/adhkar/data/repositories/tasbeeh_reminder_repository_impl.dart';
import 'package:sana/features/adhkar/data/repositories/tasbeeh_repository_impl.dart';
import 'package:sana/features/adhkar/data/services/just_audio_adhkar_player_impl.dart';
import 'package:sana/features/adhkar/data/services/volume_buttons_channel_service.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_settings_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/custom_azkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/favorites_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/reminders_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_reminder_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_repository.dart';
import 'package:sana/features/adhkar/domain/services/adhkar_audio_player.dart';
import 'package:sana/features/adhkar/domain/services/count_cooldown.dart';
import 'package:sana/features/adhkar/domain/services/volume_buttons_service.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/editor/category_editor_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reminder/reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';

/// Adhkar registrations, called from `initDependencies`.
///
/// Services, data sources, and repositories are lazy singletons; cubits are
/// factories so every view gets its own instance.
void setupAdhkarDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<AdhkarAudioPlayer>(JustAudioAdhkarPlayerImpl.new)
    ..registerLazySingleton<VolumeButtonsService>(
      VolumeButtonsChannelService.new,
    )
    ..registerLazySingleton<BundledAzkarDataSource>(
      () => BundledAzkarDataSource(bundle: rootBundle),
    )
    ..registerLazySingleton<CustomAzkarRepository>(
      () => CustomAzkarRepositoryImpl(
        getIt<LocalStorage>(),
        logger: getIt<AppLogger>(),
      ),
    )
    ..registerLazySingleton<AdhkarRepository>(
      () => AdhkarRepositoryImpl(
        getIt<BundledAzkarDataSource>(),
        customRepository: getIt<CustomAzkarRepository>(),
        logger: getIt<AppLogger>(),
      ),
    )
    ..registerLazySingleton<AdhkarSettingsRepository>(
      () => AdhkarSettingsRepositoryImpl(
        getIt<LocalStorage>(),
        logger: getIt<AppLogger>(),
      ),
    )
    ..registerLazySingleton<FavoritesRepository>(
      () => FavoritesRepositoryImpl(
        getIt<LocalStorage>(),
        logger: getIt<AppLogger>(),
      ),
    )
    ..registerFactory<CategoriesCubit>(
      () => CategoriesCubit(
        getIt<AdhkarRepository>(),
        getIt<FavoritesRepository>(),
        getIt<CustomAzkarRepository>(),
      ),
    )
    ..registerFactory<ReadingSettingsCubit>(
      () => ReadingSettingsCubit(getIt<AdhkarSettingsRepository>()),
    )
    ..registerFactory<ReaderCubit>(
      () => ReaderCubit(
        repository: getIt<AdhkarRepository>(),
        settingsRepository: getIt<AdhkarSettingsRepository>(),
        audioPlayer: getIt<AdhkarAudioPlayer>(),
        volumeButtons: getIt<VolumeButtonsService>(),
        countCooldown: CountCooldown(),
        customRepository: getIt<CustomAzkarRepository>(),
      ),
    )
    ..registerFactory<CategoryEditorCubit>(
      () => CategoryEditorCubit(
        adhkarRepository: getIt<AdhkarRepository>(),
        customRepository: getIt<CustomAzkarRepository>(),
      ),
    )
    ..registerLazySingleton<TasbeehRepository>(
      () => TasbeehRepositoryImpl(
        getIt<LocalStorage>(),
        logger: getIt<AppLogger>(),
      ),
    )
    ..registerLazySingleton<TasbeehReminderRepository>(
      () => TasbeehReminderRepositoryImpl(
        getIt<LocalStorage>(),
        logger: getIt<AppLogger>(),
      ),
    )
    ..registerFactory<TasbeehCubit>(
      () => TasbeehCubit(
        repository: getIt<TasbeehRepository>(),
        settingsRepository: getIt<AdhkarSettingsRepository>(),
        volumeButtons: getIt<VolumeButtonsService>(),
        countCooldown: CountCooldown(),
      ),
    )
    ..registerFactory<TasbeehReminderCubit>(
      () => TasbeehReminderCubit(
        repository: getIt<TasbeehReminderRepository>(),
        notifications: getIt<NotificationService>(),
      ),
    )
    ..registerLazySingleton<NotificationService>(
      () => LocalNotificationService(FlutterLocalNotificationsPlugin()),
    )
    ..registerLazySingleton<RemindersRepository>(
      () => RemindersRepositoryImpl(
        getIt<LocalStorage>(),
        logger: getIt<AppLogger>(),
      ),
    )
    ..registerFactory<ReminderCubit>(
      () => ReminderCubit(
        repository: getIt<RemindersRepository>(),
        notifications: getIt<NotificationService>(),
      ),
    );
}
