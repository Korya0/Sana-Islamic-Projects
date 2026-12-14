import 'package:flutter_test/flutter_test.dart';
import 'package:sana/app.dart';
import 'package:sana/core/cubit/theme/theme_cubit.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/storage/local_storage.dart';

void main() {
  setUpAll(() {
    // Real Hive init (path_provider) does not run inside testWidgets'
    // fake-async zone; register the in-memory implementation instead.
    if (!getIt.isRegistered<LocalStorage>()) {
      getIt
        ..registerSingleton<LocalStorage>(InMemoryLocalStorage())
        ..registerFactory<ThemeCubit>(() => ThemeCubit(getIt<LocalStorage>()));
    }
  });

  testWidgets('app launches to home', (tester) async {
    await tester.pumpWidget(const App());
    // Finite pumps only: the home showcase skeleton/marquee keep animating.
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('سَـنَـا'), findsOneWidget);
  });
}
