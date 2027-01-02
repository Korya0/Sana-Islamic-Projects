import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_group.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_shelf.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_surah.dart';
import 'package:sana/features/adhkar/domain/entities/favorite_categories_data.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_section.dart';

import '../../../../../helpers/fake_custom_azkar_repository.dart';
import '../../../../../helpers/fake_favorites_repository.dart';
import '../../../../../helpers/pump_app.dart';

const _morning = AzkarCategory(
  key: 'cat-001',
  title: 'أذكار الصباح',
  cardTitle: 'أذكار الصباح',
  groupId: 'daily',
);
const _evening = AzkarCategory(
  key: 'cat-002',
  title: 'أذكار المساء',
  cardTitle: 'أذكار المساء',
  groupId: 'daily',
);
const _sleep = AzkarCategory(
  key: 'cat-029',
  title: 'أذكار النوم',
  cardTitle: 'أذكار النوم',
  groupId: 'sleep',
);

final class _StubRepository implements AdhkarRepository {
  List<AzkarCategory> categories = const [_morning, _evening, _sleep];
  List<AzkarGroup> groups = const [
    AzkarGroup(id: 'daily', title: 'اليوم والليلة'),
  ];
  List<AzkarShelf> shelves = const [
    AzkarShelf(
      id: 'duas',
      title: 'أدعية جامعة',
      categories: [
        AzkarCategory(
          key: 'dua-jawami',
          title: 'جوامع الدعاء',
          cardTitle: 'جوامع الدعاء',
          kind: AzkarCategoryKind.collection,
        ),
      ],
    ),
  ];
  List<AzkarSurah> surahs = const [AzkarSurah(number: 1, name: 'الفاتحة')];
  Failure? failure;
  Completer<void>? gate;
  int attempts = 0;

  @override
  Future<Result<List<AzkarCategory>>> getCategories() async {
    attempts++;
    final currentGate = gate;
    if (currentGate != null) await currentGate.future;
    final currentFailure = failure;
    if (currentFailure != null) return FailureResult(currentFailure);
    return Success(categories);
  }

  @override
  Future<Result<List<AzkarItem>>> getItems(String categoryKey) async =>
      const Success([]);

  @override
  Future<Result<List<AzkarGroup>>> getGroups() async => Success(groups);

  @override
  Future<Result<List<AzkarShelf>>> getShelves() async => Success(shelves);

  @override
  Future<Result<List<AzkarSurah>>> getQuranSurahs() async => Success(surahs);
}

void main() {
  late _StubRepository repository;
  late FakeFavoritesRepository favorites;
  late List<AzkarCategory> tapped;
  late List<AzkarCategory> longPressed;
  late int addCalls;

  setUp(() {
    repository = _StubRepository();
    favorites = FakeFavoritesRepository();
    tapped = [];
    longPressed = [];
    addCalls = 0;
  });

  Future<void> pumpSection(WidgetTester tester, {bool settle = true}) async {
    await pumpApp(
      tester,
      BlocProvider<CategoriesCubit>(
        create: (_) =>
            CategoriesCubit(repository, favorites, FakeCustomAzkarRepository())
              ..load(),
        child: SizedBox(
          height: 600,
          child: AdhkarHomeSection(
            onCategoryTap: tapped.add,
            onCategoryLongPress: longPressed.add,
            onAddCategoryTap: () => addCalls++,
          ),
        ),
      ),
      settle: false,
    );
    await tester.pump();
    if (settle) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  testWidgets('the skeleton waits out the short-load window', (tester) async {
    repository.gate = Completer<void>();

    await pumpSection(tester, settle: false);

    expect(find.text('الأذكار'), findsOneWidget);
    expect(find.byIcon(AppIcons.add), findsOneWidget);
    expect(find.byType(AppSkeleton), findsNothing);

    await tester.pump(AppDurations.ms300);

    expect(find.byType(AppSkeleton), findsWidgets);
    repository.gate!.complete();
  });

  testWidgets('loaded home shows default shortcuts and section cards', (
    tester,
  ) async {
    await pumpSection(tester);

    expect(find.text('الصباح'), findsOneWidget);
    expect(find.text('المساء'), findsOneWidget);
    expect(find.text('حصن المسلم'), findsOneWidget);
    expect(find.text('الرقية الشرعية'), findsOneWidget);
    expect(find.text('أدعية جامعة'), findsOneWidget);
    expect(find.text('أدعية الأهل'), findsOneWidget);
    expect(find.text('الأدعية القرآنية'), findsOneWidget);
    expect(find.text('إضافة ذكر'), findsOneWidget);
  });

  testWidgets('tapping a default shortcut opens its category reader', (
    tester,
  ) async {
    await pumpSection(tester);

    await tester.tap(find.text('الصباح'));
    await tester.pump();

    expect(tapped.map((c) => c.key), ['cat-001']);
  });

  testWidgets('add action in header reports its tap', (tester) async {
    await pumpSection(tester);

    await tester.tap(find.text('إضافة ذكر'));
    await tester.pump();

    expect(addCalls, 1);
  });

  testWidgets('failure shows error state and retry reloads', (tester) async {
    repository.failure = const UnknownFailure();

    await pumpSection(tester);

    expect(find.text('حدث خطأ'), findsOneWidget);

    repository.failure = null;
    await tester.tap(find.text('حاول مرة أخرى'));
    await tester.pumpAndSettle();

    expect(repository.attempts, 2);
    expect(find.text('حصن المسلم'), findsOneWidget);
  });

  testWidgets('pinning another category keeps default shortcuts visible', (
    tester,
  ) async {
    repository.categories = const [
      _morning,
      _evening,
      _sleep,
      AzkarCategory(
        key: 'hisn-002',
        title: 'دعاء السفر',
        cardTitle: 'السفر',
        groupId: 'travel',
      ),
    ];
    favorites.stored = const FavoriteCategoriesData(keys: ['hisn-002']);

    await pumpSection(tester);

    expect(find.text('الصباح'), findsOneWidget);
    expect(find.text('المساء'), findsOneWidget);
    expect(find.text('السفر'), findsOneWidget);
  });

  testWidgets('default-pinned shortcut ignores long-press actions', (
    tester,
  ) async {
    await pumpSection(tester);

    await tester.longPress(find.text('الصباح'));
    await tester.pump();

    expect(longPressed, isEmpty);
  });

  testWidgets('user-pinned shortcut reports long-press actions', (
    tester,
  ) async {
    repository.categories = const [
      _morning,
      _evening,
      _sleep,
      AzkarCategory(
        key: 'hisn-002',
        title: 'دعاء السفر',
        cardTitle: 'السفر',
        groupId: 'travel',
      ),
    ];
    favorites.stored = const FavoriteCategoriesData(keys: ['hisn-002']);

    await pumpSection(tester);

    await tester.longPress(find.text('السفر'));
    await tester.pump();

    expect(longPressed.map((c) => c.key), ['hisn-002']);
  });
}
