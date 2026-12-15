import 'package:flutter_test/flutter_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/cubit/theme/theme_cubit.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/features/home/presentation/views/home_view.dart';

// Root smoke test; in-memory storage avoids Hive platform directories here.
void main() {
  setUp(() {
    if (!getIt.isRegistered<ThemeCubit>()) {
      getIt
        ..registerSingleton<LocalStorage>(InMemoryLocalStorage())
        ..registerFactory<ThemeCubit>(() => ThemeCubit(getIt<LocalStorage>()));
    }
  });

  tearDown(() async => getIt.reset());

  testWidgets('app launches to placeholder home', (tester) async {
    await tester.pumpWidget(const App());
    // No pumpAndSettle: the temporary preview animates forever.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.text('سَـنَـا'), findsOneWidget);
  });
}
