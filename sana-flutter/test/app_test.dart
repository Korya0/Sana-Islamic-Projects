import 'package:flutter_test/flutter_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/cubit/theme/theme_cubit.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/features/adhkar/data/repositories/fake_adhkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/home/presentation/views/home_view.dart';

// Root smoke test; in-memory storage avoids Hive platform directories here.
void main() {
  setUp(() {
    if (!getIt.isRegistered<ThemeCubit>()) {
      getIt
        ..registerSingleton<LocalStorage>(InMemoryLocalStorage())
        ..registerFactory<ThemeCubit>(() => ThemeCubit(getIt<LocalStorage>()))
        ..registerLazySingleton<AdhkarRepository>(FakeAdhkarRepository.new)
        ..registerFactory<CategoriesCubit>(
          () => CategoriesCubit(getIt<AdhkarRepository>()),
        );
    }
  });

  tearDown(() async => getIt.reset());

  testWidgets('app launches to placeholder home', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.text('الأذكار'), findsOneWidget);
  });
}
