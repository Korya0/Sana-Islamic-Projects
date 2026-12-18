import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/result.dart';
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
  @override
  Future<Result<List<NameOfAllahModel>>> getAll() async =>
      const Success(_sampleNames);
}

void main() {
  Future<void> pumpDetail(
    WidgetTester tester, {
    int initialId = 1,
    double textScale = 1.0,
  }) async {
    final cubit = NamesOfAllahCubit(_FakeDetailRepository());
    addTearDown(cubit.close);
    await cubit.load();

    await pumpApp(
      tester,
      BlocProvider<NamesOfAllahCubit>.value(
        value: cubit,
        child: NamesOfAllahDetailView(initialId: initialId),
      ),
      textScaler: TextScaler.linear(textScale),
    );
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
}
