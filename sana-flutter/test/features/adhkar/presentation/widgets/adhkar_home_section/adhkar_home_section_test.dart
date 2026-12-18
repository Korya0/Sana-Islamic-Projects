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
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/favorite_categories_data.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_grid_cell.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_section.dart';

import '../../../../../helpers/pump_app.dart';
import '../../../../../helpers/fake_custom_azkar_repository.dart';
import '../../../../../helpers/fake_favorites_repository.dart';

const _sleep = AzkarCategory(
  key: 'sleep',
  title: 'أذكار النوم',
  cardTitle: 'النوم',
);
const _mosque = AzkarCategory(
  key: 'mosque',
  title: 'أذكار المسجد',
  cardTitle: 'المسجد',
);

final class _StubRepository implements AdhkarRepository {
  List<AzkarCategory> categories = const [_sleep, _mosque];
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
  Future<Result<List<AzkarItem>>> getItems(String categoryKey) async {
    return const Success([]);
  }
}

void main() {
  late _StubRepository repository;
  late FakeFavoritesRepository favorites;
  late List<AzkarCategory> tapped;
  late List<AzkarCategory> longPressed;
  late int optionsCalls;
  late int addCalls;

  setUp(() {
    repository = _StubRepository();
    favorites = FakeFavoritesRepository();
    tapped = [];
    longPressed = [];
    optionsCalls = 0;
    addCalls = 0;
  });

  Future<void> pumpSection(WidgetTester tester, {bool settle = true}) {
    return pumpApp(
      tester,
      BlocProvider<CategoriesCubit>(
        create: (_) =>
            CategoriesCubit(repository, favorites, FakeCustomAzkarRepository())
              ..load(),
        child: AdhkarHomeSection(
          onCategoryTap: tapped.add,
          onCategoryLongPress: longPressed.add,
          onAddCategoryTap: () => addCalls++,
          onOptionsPressed: () => optionsCalls++,
        ),
      ),
      settle: settle,
    );
  }

  testWidgets('the skeleton waits out the short-load window', (tester) async {
    repository.gate = Completer<void>();

    await pumpSection(tester, settle: false);

    // Static chrome renders for real; the bones wait for the delay.
    expect(find.text('الأذكار'), findsOneWidget);
    expect(find.byIcon(AppIcons.more), findsOneWidget);
    expect(find.byType(AppSkeleton), findsNothing);

    await tester.pump(AppDurations.ms300);

    expect(find.byType(AppSkeleton), findsOneWidget);
    repository.gate!.complete();
  });

  testWidgets('loaded grid shows cards and reports taps', (tester) async {
    await pumpSection(tester);

    expect(find.text('الأذكار'), findsOneWidget);
    expect(find.text('النوم'), findsOneWidget);
    expect(find.text('المسجد'), findsOneWidget);
    expect(find.text('إضافة ذكر'), findsOneWidget);

    await tester.tap(find.text('المسجد'));
    await tester.pump();

    expect(tapped.map((category) => category.key), ['mosque']);
  });

  testWidgets('many categories scroll inside the card', (tester) async {
    repository.categories = List.generate(
      20,
      (index) => AzkarCategory(
        key: 'category_$index',
        title: 'فئة $index',
        cardTitle: 'فئة $index',
      ),
    );

    await pumpSection(tester);

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.position.maxScrollExtent, greaterThan(0));

    await tester.drag(find.byType(GridView), const Offset(0, -200));
    await tester.pump();

    expect(scrollable.position.pixels, greaterThan(0));
  });

  testWidgets('add-category cell reports its tap', (tester) async {
    await pumpSection(tester);

    await tester.tap(find.text('إضافة ذكر'));
    await tester.pump();

    expect(addCalls, 1);
  });

  testWidgets('options action in the section header fires', (tester) async {
    await pumpSection(tester);

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pump();

    expect(optionsCalls, 1);
  });

  testWidgets('failure shows error state and retry reloads', (tester) async {
    repository.failure = const UnknownFailure();

    await pumpSection(tester);

    expect(find.text('حدث خطأ'), findsOneWidget);
    expect(find.text('حدث خطأ غير متوقع'), findsOneWidget);

    repository.failure = null;
    await tester.tap(find.text('حاول مرة أخرى'));
    await tester.pumpAndSettle();

    expect(repository.attempts, 2);
    expect(find.text('النوم'), findsOneWidget);
  });

  testWidgets('empty categories show the empty state', (tester) async {
    repository.categories = const [];

    await pumpSection(tester);

    expect(find.text('لا توجد فئات أذكار متاحة حاليًا'), findsOneWidget);
    // The empty state offers creating the first category.
    expect(find.text('إضافة ذكر'), findsOneWidget);
  });

  testWidgets('pinned categories render first and keep their stable order', (
    tester,
  ) async {
    favorites.stored = const FavoriteCategoriesData(keys: ['mosque']);

    await pumpSection(tester);

    final keys = tester
        .widgetList<AdhkarHomeGridCell>(find.byType(AdhkarHomeGridCell))
        .map((cell) => cell.category?.key ?? 'add')
        .toList();
    expect(keys, ['mosque', 'sleep', 'add']);
  });

  testWidgets('the bookmark marker appears only on pinned cells', (
    tester,
  ) async {
    favorites.stored = const FavoriteCategoriesData(keys: ['sleep']);

    await pumpSection(tester);

    expect(find.byIcon(AppIcons.bookmark), findsOneWidget);
    final pinnedCell = tester.widget<AdhkarHomeGridCell>(
      find.ancestor(
        of: find.text('النوم'),
        matching: find.byType(AdhkarHomeGridCell),
      ),
    );
    expect(pinnedCell.isFavorite, isTrue);
  });

  testWidgets('long-press reports the category and the add cell has none', (
    tester,
  ) async {
    await pumpSection(tester);

    await tester.longPress(find.text('المسجد'));
    await tester.pump();

    expect(longPressed.map((category) => category.key), ['mosque']);

    await tester.longPress(find.text('إضافة ذكر'));
    await tester.pump();

    expect(longPressed.map((category) => category.key), ['mosque']);
  });
}
