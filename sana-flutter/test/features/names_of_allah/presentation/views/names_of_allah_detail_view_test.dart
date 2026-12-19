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
import 'package:sana/features/names_of_allah/presentation/views/names_of_allah_detail_view.dart';

import '../../../../helpers/pump_app.dart';

const _sampleNames = [
  NameOfAllahModel(
    id: 1,
    name: 'الأول',
    nameArabic: 'الأوَّلُ',
    meaning: 'الذي ليس قبله شيء',
    explanation: 'شرح الاسم الأول',
    quranEvidence: [
      NameEvidenceModel(
        text: 'هُوَ الْأَوَّلُ وَالْآخِرُ',
        source: 'سورة الحديد، الآية: ٣',
      ),
    ],
    hadithEvidence: [
      NameEvidenceModel(
        text: 'اللَّهم أنت الأول فليس قبلك شيء',
        source: 'أخرجه مسلم',
      ),
    ],
    scholarlyStatements: ['قول ابن القيم'],
    relatedNames: ['الآخر'],
  ),
  NameOfAllahModel(
    id: 2,
    name: 'الآخر',
    nameArabic: 'الآخِرُ',
    meaning: 'الذي ليس بعده شيء',
    explanation: 'شرح الاسم الآخر',
    quranEvidence: [],
    hadithEvidence: [],
    scholarlyStatements: [],
    relatedNames: [],
  ),
];

final class _FakeDetailRepository implements NamesOfAllahRepository {
  _FakeDetailRepository({this.completer, this.shouldFail = false});

  Completer<Result<List<NameOfAllahModel>>>? completer;
  bool shouldFail;

  @override
  Future<Result<List<NameOfAllahModel>>> getAll() {
    final pending = completer;
    if (pending != null) return pending.future;
    if (shouldFail) {
      return Future.value(const FailureResult(UnknownFailure()));
    }
    return Future.value(const Success(_sampleNames));
  }
}

void main() {
  Future<NamesOfAllahCubit> pumpDetail(
    WidgetTester tester, {
    int? initialId = 1,
    double textScale = 1.0,
    _FakeDetailRepository? repository,
    bool load = true,
    bool settle = true,
  }) async {
    final cubit = NamesOfAllahCubit(repository ?? _FakeDetailRepository());
    addTearDown(cubit.close);
    if (load) await cubit.load();

    await pumpApp(
      tester,
      BlocProvider<NamesOfAllahCubit>.value(
        value: cubit,
        child: NamesOfAllahDetailView(initialId: initialId),
      ),
      textScaler: TextScaler.linear(textScale),
      settle: settle,
    );
    return cubit;
  }

  testWidgets('displays all sections and hides empty ones on next', (
    tester,
  ) async {
    await pumpDetail(tester);

    expect(find.text('الأوَّلُ'), findsWidgets);
    expect(find.text('الذي ليس قبله شيء'), findsOneWidget);
    expect(find.text('شرح الاسم الأول'), findsOneWidget);
    expect(find.text('هُوَ الْأَوَّلُ وَالْآخِرُ'), findsOneWidget);
    expect(find.text('اللَّهم أنت الأول فليس قبلك شيء'), findsOneWidget);
    expect(find.text('قول ابن القيم'), findsOneWidget);
    expect(find.text('الآخِرُ'), findsOneWidget);

    // Tap Next to move to id 2 (which has no optional sections).
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    expect(find.text('الذي ليس بعده شيء'), findsOneWidget);
    expect(find.text('الأدلة من القرآن الكريم'), findsNothing);
    expect(find.text('الأدلة من السنة النبوية'), findsNothing);
    expect(find.text('أقوال العلماء'), findsNothing);
    expect(find.text('أسماء مرتبطة'), findsNothing);
  });

  testWidgets('related name chip navigates to the target name', (tester) async {
    await pumpDetail(tester);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الآخِرُ').last);
    await tester.pumpAndSettle();

    expect(find.text('الذي ليس بعده شيء'), findsOneWidget);
  });

  testWidgets('Previous disabled on first and Next disabled on last', (
    tester,
  ) async {
    await pumpDetail(tester);

    final prevButton = tester.widget<OutlinedButton>(
      find.byType(OutlinedButton),
    );
    expect(prevButton.onPressed, isNull);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    final nextButton = tester.widget<ElevatedButton>(
      find.byType(ElevatedButton),
    );
    expect(nextButton.onPressed, isNull);
  });

  testWidgets('holds up at 200% text scale without overflow', (tester) async {
    await pumpDetail(tester, textScale: 2.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fitting content does not scroll needlessly', (tester) async {
    await pumpDetail(tester, initialId: 2);

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.extentAfter, 0);
  });

  testWidgets('long content keeps a positive scroll extent', (tester) async {
    await pumpDetail(tester);

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.extentAfter, greaterThan(0));
  });

  testWidgets('shows loading skeleton while the name loads', (tester) async {
    final completer = Completer<Result<List<NameOfAllahModel>>>();
    final cubit = NamesOfAllahCubit(
      _FakeDetailRepository(completer: completer),
    );
    addTearDown(cubit.close);
    unawaited(cubit.load());

    await pumpApp(
      tester,
      BlocProvider<NamesOfAllahCubit>.value(
        value: cubit,
        child: const NamesOfAllahDetailView(initialId: 1),
      ),
      settle: false,
    );
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);
    expect(find.text('الأوَّلُ'), findsNothing);

    completer.complete(const Success(_sampleNames));
    await tester.pumpAndSettle();
  });

  testWidgets('shows error with retry and reloads', (tester) async {
    final repository = _FakeDetailRepository(shouldFail: true);
    await pumpDetail(tester, repository: repository);

    expect(find.text('تعذّر تحميل أسماء الله الحسنى'), findsOneWidget);

    repository.shouldFail = false;
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();

    expect(find.text('الأوَّلُ'), findsWidgets);
  });

  testWidgets('shows not-found state for an unknown id', (tester) async {
    await pumpDetail(tester, initialId: 99);

    expect(find.text('هذا الاسم غير موجود'), findsOneWidget);
    expect(find.text('رجوع'), findsOneWidget);
  });

  testWidgets('shows not-found state when no id is given', (tester) async {
    await pumpDetail(tester, initialId: null);

    expect(find.text('هذا الاسم غير موجود'), findsOneWidget);
  });

  testWidgets('back returns to the previously viewed name', (tester) async {
    await pumpDetail(tester);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('الذي ليس بعده شيء'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('الذي ليس قبله شيء'), findsOneWidget);
  });
}
