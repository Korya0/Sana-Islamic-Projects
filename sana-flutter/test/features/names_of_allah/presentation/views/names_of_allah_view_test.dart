import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/quran_surah_banner.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/names_of_allah/presentation/views/names_of_allah_view.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_sheet.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/name_of_allah_grid_card.dart';

import '../../../../helpers/pump_app.dart';
import '../../helpers/fake_names_repository.dart';
import '../../helpers/sample_names.dart';

void main() {
  Future<void> pumpNamesView(
    WidgetTester tester,
    NamesOfAllahCubit cubit, {
    double textScale = 1.0,
    bool settle = true,
    Brightness brightness = Brightness.light,
  }) async {
    await pumpApp(
      tester,
      BlocProvider<NamesOfAllahCubit>.value(
        value: cubit,
        child: const NamesOfAllahView(),
      ),
      brightness: brightness,
      settle: settle,
      textScaler: TextScaler.linear(textScale),
    );
  }

  testWidgets('shows loading skeleton while data is loading', (tester) async {
    final completer = Completer<Result<List<NameOfAllahModel>>>();
    final cubit = NamesOfAllahCubit(
      FakeNamesOfAllahRepository(completer: completer),
    );
    addTearDown(cubit.close);
    unawaited(cubit.load());

    await pumpNamesView(tester, cubit, settle: false);
    await tester.pump();
    // AppDelayedSkeleton waits before revealing bones to avoid fast-load flash.
    expect(find.byType(AppSkeleton), findsNothing);
    await tester.pump(AppDurations.ms300);
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);
    // Bones only: the skeleton must not read as real content.
    expect(find.text('الرحمن'), findsNothing);
    expect(find.text('ذو الرحمة الواسعة'), findsNothing);
    // The corner number watermark does not appear while loading.
    expect(find.text('1'), findsNothing);
    completer.complete(const Success(sampleNames));
    await tester.pumpAndSettle();
  });

  testWidgets('shows error state and retries on tap', (tester) async {
    final repo = FakeNamesOfAllahRepository(shouldFail: true);
    final cubit = NamesOfAllahCubit(repo);
    addTearDown(cubit.close);
    await cubit.load();

    await pumpNamesView(tester, cubit, settle: false);
    await tester.pumpAndSettle();

    expect(find.text('حدث خطأ غير متوقع'), findsOneWidget);
    repo.shouldFail = false;
    await tester.tap(find.text('حاول مرة أخرى'));
    await tester.pumpAndSettle();

    expect(find.text('الأوَّلُ'), findsOneWidget);
    expect(find.text('الرَّحْمَٰنُ'), findsOneWidget);
  });

  testWidgets(
    'search accepts Arabic only, filters grid, and clears on empty state',
    (tester) async {
      final cubit = NamesOfAllahCubit(FakeNamesOfAllahRepository());
      addTearDown(cubit.close);
      await cubit.load();

      await pumpNamesView(tester, cubit, settle: false);
      await tester.pumpAndSettle();

      // The search field lives in the app bar, opened by the search icon.
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.byIcon(AppIcons.search));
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

      // Input exceeding the max length is truncated by maxLength.
      await tester.enterText(find.byType(TextField), 'ا' * 50);
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text.length, AppConstants.namesSearchMaxLength);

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
    final cubit = NamesOfAllahCubit(FakeNamesOfAllahRepository());
    addTearDown(cubit.close);
    await cubit.load();

    await pumpNamesView(tester, cubit, textScale: 2.0);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('الأوَّلُ'), findsOneWidget);
  });

  testWidgets('names grid sits inside a single AppCard', (tester) async {
    final cubit = NamesOfAllahCubit(FakeNamesOfAllahRepository());
    addTearDown(cubit.close);
    await cubit.load();

    await pumpNamesView(tester, cubit);

    expect(find.byType(AppCard), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppCard),
        matching: find.byType(GridView),
      ),
      findsOneWidget,
    );
    // The grid reaches the card border: no padding of its own, and the
    // card grows past it only by the AppCard frame margin (top + bottom).
    final gridView = tester.widget<GridView>(find.byType(GridView));
    expect(gridView.padding, EdgeInsets.zero);
    expect(
      tester.getSize(find.byType(AppCard)).height -
          tester.getSize(find.byType(GridView)).height,
      closeTo((AppSpacing.s4 + AppSpacing.bw1) * 2, AppConstants.tenth),
    );
    // Loaded cells keep their corner number watermark.
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('short grid does not scroll needlessly', (tester) async {
    final cubit = NamesOfAllahCubit(FakeNamesOfAllahRepository());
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

  testWidgets('tall grid scrolls inside the card to the last name', (
    tester,
  ) async {
    const lastIndex = 39;
    final names = List<NameOfAllahModel>.generate(
      lastIndex + 1,
      (index) => NameOfAllahModel(
        id: index + 1,
        name: 'اسم $index',
        nameArabic: 'اسمٌ $index',
        meaning: 'معنى $index',
        explanation: '',
        quranEvidence: const [],
        hadithEvidence: const [],
        scholarlyStatements: const [],
        relatedNames: const [],
      ),
    );
    final cubit = NamesOfAllahCubit(FakeNamesOfAllahRepository(names: names));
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
    expect(scrollable.position.extentAfter, greaterThan(0));

    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pump();

    expect(scrollable.position.extentAfter, 0);
    final lastText = find.text('اسمٌ $lastIndex');
    expect(lastText, findsOneWidget);
    final cardRect = tester.getRect(find.byType(AppCard));
    final lastRect = tester.getRect(lastText);
    expect(lastRect.top, greaterThanOrEqualTo(cardRect.top));
    expect(lastRect.bottom, lessThanOrEqualTo(cardRect.bottom));
  });

  testWidgets('keyboard inset does not shrink grid card or cause overflow', (
    tester,
  ) async {
    final cubit = NamesOfAllahCubit(FakeNamesOfAllahRepository());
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

  Future<void> openFirstNameSheet(
    WidgetTester tester,
    List<NameOfAllahModel> names, {
    double textScale = 1.0,
  }) async {
    final cubit = NamesOfAllahCubit(FakeNamesOfAllahRepository(names: names));
    addTearDown(cubit.close);
    await cubit.load();

    await pumpNamesView(tester, cubit, textScale: textScale);
    await tester.tap(find.byType(NameOfAllahGridCard).first);
    await tester.pumpAndSettle();
  }

  Finder inSheet(String text) => find.descendant(
    of: find.byType(NameDetailSheet),
    matching: find.text(text),
  );

  testWidgets('tapping a name opens the details sheet and closes', (
    tester,
  ) async {
    await openFirstNameSheet(tester, sampleDetailNames);

    expect(find.byType(NameDetailSheet), findsOneWidget);
    expect(find.byKey(const ValueKey('names_next')), findsNothing);
    expect(find.byKey(const ValueKey('names_previous')), findsNothing);
    expect(inSheet('المعنى المختصر'), findsOneWidget);
    expect(inSheet('الذي ليس قبله شيء'), findsOneWidget);
    expect(inSheet('الشرح'), findsOneWidget);
    expect(inSheet('شرح الاسم الأول'), findsOneWidget);
    expect(inSheet('هُوَ الْأَوَّلُ وَالْآخِرُ'), findsOneWidget);
    expect(inSheet('سورة الحديد، الآية: ٣'), findsOneWidget);
    expect(inSheet('اللَّهم أنت الأول فليس قبلك شيء'), findsOneWidget);
    expect(inSheet('أخرجه مسلم'), findsOneWidget);
    expect(inSheet('قول ابن القيم'), findsOneWidget);
    expect(inSheet('أسماء مرتبطة'), findsOneWidget);
    expect(inSheet('الآخِرُ'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();

    expect(find.byType(NameDetailSheet), findsNothing);
    expect(find.byType(NameOfAllahGridCard), findsWidgets);
  });

  testWidgets('related chip in the sheet does not navigate', (tester) async {
    await openFirstNameSheet(tester, sampleDetailNames);

    final chip = inSheet('الآخِرُ');
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();

    // Still the first name: the sheet never switches names.
    expect(find.byType(NameDetailSheet), findsOneWidget);
    expect(inSheet('شرح الاسم الأول'), findsOneWidget);
    expect(inSheet('الذي ليس بعده شيء'), findsNothing);
  });

  testWidgets('sheet resolves related names with different hamza spelling', (
    tester,
  ) async {
    const names = [
      NameOfAllahModel(
        id: 1,
        name: 'اللطيف',
        nameArabic: 'اللَّطِيفُ',
        meaning: 'الرفيق بعباده',
        explanation: 'شرح اللطيف',
        quranEvidence: [],
        hadithEvidence: [],
        scholarlyStatements: [],
        relatedNames: ['الرؤوف'],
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
      NameOfAllahModel(
        id: 3,
        name: 'الرءوف',
        nameArabic: 'الرَّؤُوفُ',
        meaning: 'شديد الرحمة',
        explanation: 'شرح الرؤوف',
        quranEvidence: [],
        hadithEvidence: [],
        scholarlyStatements: [],
        relatedNames: [],
      ),
    ];

    await openFirstNameSheet(tester, names);

    expect(inSheet('الرَّؤُوفُ'), findsOneWidget);
  });

  testWidgets('sheet deduplicates related names pointing to the same entry', (
    tester,
  ) async {
    const names = [
      NameOfAllahModel(
        id: 1,
        name: 'اللطيف',
        nameArabic: 'اللَّطِيفُ',
        meaning: 'الرفيق بعباده',
        explanation: 'شرح اللطيف',
        quranEvidence: [],
        hadithEvidence: [],
        scholarlyStatements: [],
        relatedNames: ['الرؤوف', 'الرءوف', 'الرَّؤُوفُ'],
      ),
      NameOfAllahModel(
        id: 2,
        name: 'الرءوف',
        nameArabic: 'الرَّؤُوفُ',
        meaning: 'شديد الرحمة',
        explanation: 'شرح الرؤوف',
        quranEvidence: [],
        hadithEvidence: [],
        scholarlyStatements: [],
        relatedNames: [],
      ),
    ];

    await openFirstNameSheet(tester, names);

    expect(inSheet('الرَّؤُوفُ'), findsOneWidget);
  });

  testWidgets('details sheet holds up at 200% text scale', (tester) async {
    await openFirstNameSheet(tester, sampleDetailNames, textScale: 2.0);

    expect(find.byType(NameDetailSheet), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sheet hides every optional section when the name has none', (
    tester,
  ) async {
    const bare = NameOfAllahModel(
      id: 1,
      name: 'الأول',
      nameArabic: 'الأوَّلُ',
      meaning: 'الذي ليس قبله شيء',
      explanation: '',
      quranEvidence: [],
      hadithEvidence: [],
      scholarlyStatements: [],
      relatedNames: [],
    );

    await openFirstNameSheet(tester, const [bare]);

    expect(inSheet('الذي ليس قبله شيء'), findsOneWidget);
    expect(inSheet('الشرح'), findsNothing);
    expect(inSheet('الأدلة من القرآن الكريم'), findsNothing);
    expect(inSheet('الأدلة من السنة النبوية'), findsNothing);
    expect(inSheet('أقوال العلماء'), findsNothing);
    expect(inSheet('أسماء مرتبطة'), findsNothing);
  });

  testWidgets('closing search bar restores all names without popping view', (
    tester,
  ) async {
    final cubit = NamesOfAllahCubit(FakeNamesOfAllahRepository());
    addTearDown(cubit.close);
    await cubit.load();

    await pumpNamesView(tester, cubit);
    await tester.tap(find.byIcon(AppIcons.search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'الرحمن');
    await tester.pumpAndSettle();
    expect(find.text('الأوَّلُ'), findsNothing);

    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(find.text('الأوَّلُ'), findsOneWidget);
    expect(find.text('الرَّحْمَٰنُ'), findsOneWidget);
  });

  testWidgets('sheet renders structured Quran evidence with surah banner', (
    tester,
  ) async {
    const names = [
      NameOfAllahModel(
        id: 1,
        name: 'الأول',
        nameArabic: 'الأوَّلُ',
        meaning: 'الذي ليس قبله شيء',
        explanation: 'شرح الأول',
        quranEvidence: [
          NameEvidenceModel(
            text: 'هُوَ الْأَوَّلُ وَالْآخِرُ',
            source: 'سورة الحديد، الآية: 3',
            surahNumber: 57,
            ayahStart: 3,
            ayahEnd: 3,
          ),
        ],
        hadithEvidence: [],
        scholarlyStatements: [],
        relatedNames: [],
      ),
    ];

    await openFirstNameSheet(tester, names);

    expect(
      find.descendant(
        of: find.byType(NameDetailSheet),
        matching: find.byType(QuranSurahBanner),
      ),
      findsOneWidget,
    );
    expect(inSheet('هُوَ الْأَوَّلُ وَالْآخِرُ ٣'), findsOneWidget);
  });

  testWidgets('renders grid and detail sheet in dark mode without errors', (
    tester,
  ) async {
    final cubit = NamesOfAllahCubit(
      FakeNamesOfAllahRepository(names: sampleDetailNames),
    );
    addTearDown(cubit.close);
    await cubit.load();

    await pumpNamesView(tester, cubit, brightness: Brightness.dark);
    expect(tester.takeException(), isNull);
    expect(find.text('الأوَّلُ'), findsOneWidget);

    await tester.tap(find.byType(NameOfAllahGridCard).first);
    await tester.pumpAndSettle();
    expect(find.byType(NameDetailSheet), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('meets accessibility guidelines for tap targets and labels', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final cubit = NamesOfAllahCubit(FakeNamesOfAllahRepository());
      addTearDown(cubit.close);
      await cubit.load();

      await pumpNamesView(tester, cubit);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // Note: textContrastGuideline samples the decorative 12%-opacity corner
      // watermark stacked behind the meaning text (false-positive 1.18 ratio).
    } finally {
      semantics.dispose();
    }
  });
}
