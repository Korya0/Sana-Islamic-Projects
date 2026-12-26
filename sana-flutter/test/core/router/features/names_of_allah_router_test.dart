import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/router/features/names_of_allah_router.dart';
import 'package:sana/core/widgets/controls/app_back_button.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/data/repositories/names_of_allah_repository.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';

import '../../../helpers/pump_app.dart';

const _sampleNames = [
  NameOfAllahModel(
    id: 1,
    name: 'الأول',
    nameArabic: 'الأوَّلُ',
    meaning: 'الذي ليس قبله شيء',
    explanation: 'شرح الأول',
    quranEvidence: [],
    hadithEvidence: [],
    scholarlyStatements: [],
    relatedNames: [],
  ),
  NameOfAllahModel(
    id: 2,
    name: 'الآخر',
    nameArabic: 'الآخِرُ',
    meaning: 'الذي ليس بعده شيء',
    explanation: 'شرح الآخر',
    quranEvidence: [],
    hadithEvidence: [],
    scholarlyStatements: [],
    relatedNames: [],
  ),
];

final class _FakeNamesRepository implements NamesOfAllahRepository {
  @override
  Future<Result<List<NameOfAllahModel>>> getAll() async =>
      const Success(_sampleNames);
}

void main() {
  tearDown(() async => getIt.reset());

  testWidgets('keeps one cubit and syncs the URL while moving between names', (
    tester,
  ) async {
    var createCalls = 0;
    getIt.registerFactory<NamesOfAllahCubit>(() {
      createCalls++;
      return NamesOfAllahCubit(_FakeNamesRepository());
    });

    final router = GoRouter(
      initialLocation: '/names-of-allah/1',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('هوم')),
        ),
        ...namesOfAllahRouteList(),
      ],
    );
    await pumpRouterApp(tester, router);
    await tester.pumpAndSettle();

    expect(find.text('الذي ليس قبله شيء'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('names_next')));
    await tester.pumpAndSettle();

    expect(find.text('الذي ليس بعده شيء'), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/names-of-allah/2');
    expect(createCalls, 1);

    // Back leaves the detail screen; next/previous are the only way to move
    // between names.
    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    expect(find.text('هوم'), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/');
    expect(createCalls, 1);
  });

  testWidgets('not-found back falls back to Home when opened directly', (
    tester,
  ) async {
    getIt.registerFactory<NamesOfAllahCubit>(
      () => NamesOfAllahCubit(_FakeNamesRepository()),
    );

    final router = GoRouter(
      initialLocation: '/names-of-allah/999',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('هوم')),
        ),
        ...namesOfAllahRouteList(),
      ],
    );
    await pumpRouterApp(tester, router);
    await tester.pumpAndSettle();

    expect(find.text('هذا الاسم غير موجود'), findsOneWidget);

    await tester.tap(find.text('رجوع'));
    await tester.pumpAndSettle();

    expect(find.text('هوم'), findsOneWidget);
  });
}
