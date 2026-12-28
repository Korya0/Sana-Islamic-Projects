import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/names_of_allah/presentation/views/names_of_allah_detail_view.dart';

import '../../../../helpers/pump_app.dart';
import '../../helpers/fake_names_repository.dart';
import '../../helpers/sample_names.dart';

void main() {
  Future<NamesOfAllahCubit> pumpDetail(
    WidgetTester tester, {
    int? initialId = 1,
    double textScale = 1.0,
    double? bottomViewPadding,
    FakeNamesOfAllahRepository? repository,
    bool load = true,
    bool settle = true,
  }) async {
    final cubit = NamesOfAllahCubit(
      repository ?? FakeNamesOfAllahRepository(names: sampleDetailNames),
    );
    addTearDown(cubit.close);
    if (load) await cubit.load();

    final detail = BlocProvider<NamesOfAllahCubit>.value(
      value: cubit,
      child: NamesOfAllahDetailView(initialId: initialId),
    );
    await pumpApp(
      tester,
      bottomViewPadding == null
          ? detail
          : Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  viewPadding: EdgeInsets.only(bottom: bottomViewPadding),
                ),
                child: detail,
              ),
            ),
      textScaler: TextScaler.linear(textScale),
      settle: settle,
    );
    return cubit;
  }

  void expectScreenBottomInset(WidgetTester tester) {
    final padding = tester
        .widget<SliverPadding>(find.byType(SliverPadding))
        .padding
        .resolve(TextDirection.rtl);
    expect(padding.bottom, AppSpacing.s24 + AppSpacing.s16);
  }

  testWidgets('displays all sections and hides empty ones on next', (
    tester,
  ) async {
    await pumpDetail(tester);

    expect(find.text('1'), findsNothing);
    expect(find.text('الأوَّلُ'), findsWidgets);
    expect(find.text('الذي ليس قبله شيء'), findsOneWidget);
    expect(find.text('شرح الاسم الأول'), findsOneWidget);
    expect(find.text('هُوَ الْأَوَّلُ وَالْآخِرُ'), findsOneWidget);
    expect(find.text('اللَّهم أنت الأول فليس قبلك شيء'), findsOneWidget);
    expect(find.text('قول ابن القيم'), findsOneWidget);
    // The name appears in the body and as the next preview label.
    expect(find.text('الآخِرُ'), findsWidgets);

    // Tap Next to move to id 2 (which has no optional sections).
    await tester.tap(find.byKey(const ValueKey('names_next')));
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

  testWidgets('resolves related names with different Arabic hamza spelling', (
    tester,
  ) async {
    const source = NameOfAllahModel(
      id: 1,
      name: 'اللطيف',
      nameArabic: 'اللَّطِيفُ',
      meaning: 'الرفيق بعباده',
      explanation: 'شرح اللطيف',
      quranEvidence: [],
      hadithEvidence: [],
      scholarlyStatements: [],
      relatedNames: ['الرؤوف'],
    );
    const interveningName = NameOfAllahModel(
      id: 2,
      name: 'الآخر',
      nameArabic: 'الآخِرُ',
      meaning: 'الذي ليس بعده شيء',
      explanation: 'شرح الآخر',
      quranEvidence: [],
      hadithEvidence: [],
      scholarlyStatements: [],
      relatedNames: [],
    );
    const target = NameOfAllahModel(
      id: 3,
      name: 'الرءوف',
      nameArabic: 'الرَّؤُوفُ',
      meaning: 'شديد الرحمة',
      explanation: 'شرح الرؤوف',
      quranEvidence: [],
      hadithEvidence: [],
      scholarlyStatements: [],
      relatedNames: [],
    );
    const names = [source, interveningName, target];

    await pumpDetail(
      tester,
      initialId: source.id,
      bottomViewPadding: AppSpacing.s24,
      repository: FakeNamesOfAllahRepository(names: names),
    );

    expectScreenBottomInset(tester);
    final relatedName = find.text(target.nameArabic);
    await tester.ensureVisible(relatedName);
    await tester.pumpAndSettle();
    await tester.tap(relatedName);
    await tester.pumpAndSettle();

    expect(find.text(target.meaning), findsOneWidget);
  });

  testWidgets('Previous disabled on first and Next disabled on last', (
    tester,
  ) async {
    await pumpDetail(tester);

    AppPressable button(String key) =>
        tester.widget<AppPressable>(find.byKey(ValueKey(key)));
    expect(button('names_previous').onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('names_next')));
    await tester.pumpAndSettle();

    expect(button('names_next').onPressed, isNull);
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
      FakeNamesOfAllahRepository(
        names: sampleDetailNames,
        completer: completer,
      ),
    );
    addTearDown(cubit.close);
    unawaited(cubit.load());

    await pumpApp(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            viewPadding: const EdgeInsets.only(bottom: AppSpacing.s24),
          ),
          child: BlocProvider<NamesOfAllahCubit>.value(
            value: cubit,
            child: const NamesOfAllahDetailView(initialId: 1),
          ),
        ),
      ),
      settle: false,
    );
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);
    expect(find.text('الأوَّلُ'), findsNothing);
    expectScreenBottomInset(tester);

    completer.complete(const Success(sampleDetailNames));
    await tester.pumpAndSettle();
  });

  testWidgets('shows error with retry and reloads', (tester) async {
    final repository = FakeNamesOfAllahRepository(
      names: sampleDetailNames,
      shouldFail: true,
    );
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
}
