import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/data/repositories/names_of_allah_repository.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/names_of_allah/presentation/views/names_of_allah_view.dart';

import '../../../../helpers/pump_app.dart';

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
    name: 'الرحمن',
    nameArabic: 'الرَّحْمَٰنُ',
    meaning: 'ذو الرحمة الواسعة',
    explanation: 'شرح الرحمن',
    quranEvidence: [],
    hadithEvidence: [],
    scholarlyStatements: [],
    relatedNames: [],
  ),
];

final class _FakeNamesRepository implements NamesOfAllahRepository {
  _FakeNamesRepository({this.completer, this.shouldFail = false});

  Completer<Result<List<NameOfAllahModel>>>? completer;
  bool shouldFail;

  @override
  Future<Result<List<NameOfAllahModel>>> getAll() {
    final c = completer;
    if (c != null) return c.future;
    if (shouldFail) {
      return Future.value(const FailureResult(UnknownFailure()));
    }
    return Future.value(const Success(_sampleNames));
  }
}

void main() {
  Future<void> pumpNamesView(
    WidgetTester tester,
    NamesOfAllahCubit cubit, {
    double textScale = 1.0,
    bool settle = true,
  }) async {
    await pumpApp(
      tester,
      BlocProvider<NamesOfAllahCubit>.value(
        value: cubit,
        child: const NamesOfAllahView(),
      ),
      settle: settle,
      textScaler: TextScaler.linear(textScale),
    );
  }

  testWidgets('shows loading skeleton while data is loading', (tester) async {
    final completer = Completer<Result<List<NameOfAllahModel>>>();
    final cubit = NamesOfAllahCubit(_FakeNamesRepository(completer: completer));
    addTearDown(cubit.close);
    unawaited(cubit.load());

    await pumpNamesView(tester, cubit, settle: false);
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);
    // Bones only: the skeleton must not read as real content.
    expect(find.text('الرحمن'), findsNothing);
    expect(find.text('ذو الرحمة الواسعة'), findsNothing);
    completer.complete(const Success(_sampleNames));
    await tester.pumpAndSettle();
  });

  testWidgets('shows error state and retries on tap', (tester) async {
    final repo = _FakeNamesRepository(shouldFail: true);
    final cubit = NamesOfAllahCubit(repo);
    addTearDown(cubit.close);
    await cubit.load();

    await pumpNamesView(tester, cubit, settle: false);
    await tester.pumpAndSettle();

    expect(find.text('تعذّر تحميل أسماء الله الحسنى'), findsOneWidget);
    repo.shouldFail = false;
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();

    expect(find.text('الأوَّلُ'), findsOneWidget);
    expect(find.text('الرَّحْمَٰنُ'), findsOneWidget);
  });

  testWidgets(
    'search accepts Arabic only, filters grid, and clears on empty state',
    (tester) async {
      final cubit = NamesOfAllahCubit(_FakeNamesRepository());
      addTearDown(cubit.close);
      await cubit.load();

      await pumpNamesView(tester, cubit, settle: false);
      await tester.pumpAndSettle();

      // Digits and Latin characters are stripped by AppInputFormatters.arabicText.
      await tester.enterText(find.byType(TextField), 'abc123');
      await tester.pumpAndSettle();
      expect(find.text('الأوَّلُ'), findsOneWidget);
      expect(find.text('الرَّحْمَٰنُ'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'الرحمن');
      await tester.pumpAndSettle();
      expect(find.text('الأوَّلُ'), findsNothing);
      expect(find.text('الرَّحْمَٰنُ'), findsOneWidget);

      // Input exceeding 40 Arabic characters is truncated by maxLength.
      await tester.enterText(find.byType(TextField), 'ا' * 50);
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text.length, 40);

      await tester.enterText(find.byType(TextField), 'غيرموجود');
      await tester.pumpAndSettle();
      expect(find.text('لا توجد أسماء مطابقة لبحثك'), findsOneWidget);

      await tester.tap(find.text('مسح البحث'));
      await tester.pumpAndSettle();
      expect(find.text('الأوَّلُ'), findsOneWidget);
      expect(find.text('الرَّحْمَٰنُ'), findsOneWidget);
    },
  );

  testWidgets('holds up at 200% text scale without overflow', (tester) async {
    final cubit = NamesOfAllahCubit(_FakeNamesRepository());
    addTearDown(cubit.close);
    await cubit.load();

    await pumpNamesView(tester, cubit, textScale: 2.0);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('الأوَّلُ'), findsOneWidget);
  });

  testWidgets('short grid does not scroll needlessly', (tester) async {
    final cubit = NamesOfAllahCubit(_FakeNamesRepository());
    addTearDown(cubit.close);
    await cubit.load();

    await pumpNamesView(tester, cubit);

    final scrollable = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(GridView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(scrollable.position.extentAfter, 0);
  });

  testWidgets('keyboard inset does not shrink grid card or cause overflow', (
    tester,
  ) async {
    final cubit = NamesOfAllahCubit(_FakeNamesRepository());
    addTearDown(cubit.close);
    await cubit.load();

    await pumpNamesView(tester, cubit);
    await tester.pumpAndSettle();
    final initialHeight = tester.getSize(find.byType(GridView)).height;

    await pumpApp(
      tester,
      MediaQuery(
        data: const MediaQueryData(viewInsets: EdgeInsets.only(bottom: 300)),
        child: BlocProvider<NamesOfAllahCubit>.value(
          value: cubit,
          child: const NamesOfAllahView(),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(GridView)).height, initialHeight);
  });
}
