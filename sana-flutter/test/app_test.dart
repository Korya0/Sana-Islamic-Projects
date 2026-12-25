import 'package:flutter_test/flutter_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/cubit/theme/theme_cubit.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/services/storage/local_storage.dart';

import 'helpers/fake_adhkar_repository.dart';
import 'helpers/fake_adhkar_settings_repository.dart';
import 'helpers/fake_custom_azkar_repository.dart';
import 'helpers/fake_favorites_repository.dart';
import 'helpers/fake_tasbeeh_repository.dart';

import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_settings_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/custom_azkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/favorites_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/home/presentation/views/home_view.dart';

// Root smoke test; in-memory storage avoids Hive platform directories here.
void main() {
  setUp(() {
    if (!getIt.isRegistered<ThemeCubit>()) {
      getIt
        ..registerSingleton<LocalStorage>(InMemoryLocalStorage())
        ..registerFactory<ThemeCubit>(() => ThemeCubit(getIt<LocalStorage>()))
        ..registerLazySingleton<AdhkarRepository>(FakeAdhkarRepository.new)
        ..registerLazySingleton<AdhkarSettingsRepository>(
          FakeAdhkarSettingsRepository.new,
        )
        ..registerLazySingleton<TasbeehRepository>(FakeTasbeehRepository.new)
        ..registerLazySingleton<FavoritesRepository>(
          FakeFavoritesRepository.new,
        )
        ..registerLazySingleton<CustomAzkarRepository>(
          FakeCustomAzkarRepository.new,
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
        ..registerFactory<TasbeehCubit>(
          () => TasbeehCubit(
            repository: getIt<TasbeehRepository>(),
            settingsRepository: getIt<AdhkarSettingsRepository>(),
          ),
        );
    }
  });

  tearDown(() async => getIt.reset());

  testWidgets('app launches to the home', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.text('الأذكار'), findsOneWidget);
  });
}
