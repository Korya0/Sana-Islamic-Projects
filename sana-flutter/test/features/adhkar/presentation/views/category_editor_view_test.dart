import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_back_button.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/cubits/editor/category_editor_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/editor/category_editor_state.dart';
import 'package:sana/features/adhkar/presentation/views/category_editor_view.dart';

import '../../../../helpers/fake_adhkar_repository.dart';
import '../../../../helpers/fake_custom_azkar_repository.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  const bundled = AzkarCategory(
    key: 'sleep',
    title: 'أذكار النوم',
    cardTitle: 'النوم',
  );
  const bundledItems = [
    AzkarItem(id: '1', text: 'ذكر أول', targetCount: 3),
    AzkarItem(id: '2', text: 'ذكر ثانٍ', targetCount: 5),
  ];

  late FakeCustomAzkarRepository customRepository;
  late FakeAdhkarRepository adhkarRepository;
  late int backCalls;
  late int addCalls;
  late int savedCalls;
  late int retryCalls;
  late List<EditorItem> edited;

  setUp(() {
    customRepository = FakeCustomAzkarRepository();
    adhkarRepository = FakeAdhkarRepository(
      categories: const [bundled],
      itemsByKey: const {'sleep': bundledItems},
    );
    backCalls = 0;
    addCalls = 0;
    savedCalls = 0;
    retryCalls = 0;
    edited = [];
  });

  Future<CategoryEditorCubit> pumpEditor(
    WidgetTester tester, {
    String? categoryKey,
    bool load = true,
    TextScaler? textScaler,
  }) async {
    final cubit = CategoryEditorCubit(
      adhkarRepository: adhkarRepository,
      customRepository: customRepository,
    );
    addTearDown(cubit.close);
    if (load) await cubit.load(categoryKey: categoryKey);
    // A real router: the dialogs pop themselves through go_router.
    final router = GoRouter(
      initialLocation: '/editor',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('هوم')),
        ),
        GoRoute(
          path: '/editor',
          builder: (context, state) => BlocProvider<CategoryEditorCubit>.value(
            value: cubit,
            child: CategoryEditorView(
              onBackPressed: () => backCalls++,
              onAddItemPressed: () => addCalls++,
              onEditItemPressed: edited.add,
              onSaved: () => savedCalls++,
              onRetry: () => retryCalls++,
            ),
          ),
        ),
      ],
    );
    await pumpRouterApp(tester, router, textScaler: textScaler);
    if (load) await tester.pumpAndSettle();
    return cubit;
  }

  testWidgets('loading bones the editor instead of the form', (tester) async {
    await pumpEditor(tester, load: false);

    expect(find.byType(AppSkeleton), findsOneWidget);
  });

  testWidgets('create mode shows the required name label and add action', (
    tester,
  ) async {
    await pumpEditor(tester);

    expect(find.text('قسم جديد'), findsOneWidget);
    expect(find.text('اسم قسم الأذكار *'), findsOneWidget);
    expect(find.text('إضافة ذكر'), findsOneWidget);
    expect(find.text('أضف ذكرًا واحدًا على الأقل'), findsOneWidget);
  });

  testWidgets('typing the name updates the draft', (tester) async {
    final cubit = await pumpEditor(tester);

    await tester.enterText(
      find.byKey(const ValueKey('category_editor_name_field')),
      'أذكاري',
    );
    await tester.pump();

    expect((cubit.state as CategoryEditorReady).name, 'أذكاري');
  });

  testWidgets('a short name shows its live message', (tester) async {
    await pumpEditor(tester);

    await tester.enterText(
      find.byKey(const ValueKey('category_editor_name_field')),
      'سب',
    );
    await tester.pump();

    expect(find.text('اكتب 3 حروف عربية على الأقل'), findsOneWidget);
  });

  testWidgets('a duplicate name shows its message', (tester) async {
    await pumpEditor(tester);

    await tester.enterText(
      find.byKey(const ValueKey('category_editor_name_field')),
      'أذكار النوم',
    );
    await tester.pump();

    expect(find.text('الاسم ده موجود بالفعل'), findsOneWidget);
  });

  testWidgets('add and edit actions reach the callbacks', (tester) async {
    final cubit = await pumpEditor(tester);
    cubit.addItem(const AzkarItem(id: '', text: 'ذكر مضاف', targetCount: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('category_editor_add_item')));
    await tester.tap(find.byKey(const ValueKey('editor_item_actions')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editor_item_edit_action')));
    await tester.pumpAndSettle();

    expect(addCalls, 1);
    expect(edited.single.item.text, 'ذكر مضاف');
  });

  testWidgets('remove deletes the item from the draft', (tester) async {
    final cubit = await pumpEditor(tester);
    cubit.addItem(const AzkarItem(id: '', text: 'ذكر مضاف', targetCount: 2));
    cubit.addItem(const AzkarItem(id: '', text: 'ذكر ثانٍ', targetCount: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('editor_item_actions')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editor_item_remove_action')));
    await tester.pumpAndSettle();

    expect((cubit.state as CategoryEditorReady).items, hasLength(1));
    expect(
      (cubit.state as CategoryEditorReady).items.single.item.text,
      'ذكر ثانٍ',
    );
  });

  testWidgets('built-in items keep direct edit and hide remove actions', (
    tester,
  ) async {
    final cubit = await pumpEditor(tester, categoryKey: 'sleep');

    expect(
      (cubit.state as CategoryEditorReady).mode,
      CategoryEditorMode.builtIn,
    );
    expect(find.text('تعديل القسم'), findsOneWidget);
    final field = tester.widget<TextFormField>(find.byType(TextFormField));
    expect(field.enabled, isFalse);
    expect(find.byKey(const ValueKey('editor_item_actions')), findsNothing);
    expect(find.byKey(const ValueKey('editor_item_edit')), findsNWidgets(2));
  });

  testWidgets('dragging the handle reorders the draft', (tester) async {
    final cubit = await pumpEditor(tester, categoryKey: 'sleep');

    final handle = find.byIcon(AppIcons.drag).first;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump();
    for (var step = 0; step < 6; step++) {
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect((cubit.state as CategoryEditorReady).items.first.item.id, '2');
  });

  testWidgets('dragging the row body scrolls without reordering', (
    tester,
  ) async {
    final cubit = await pumpEditor(tester, categoryKey: 'sleep');
    for (var i = 0; i < 20; i++) {
      cubit.addItem(AzkarItem(id: '', text: 'ذكر رقم $i', targetCount: 2));
    }
    await tester.pumpAndSettle();

    ScrollPosition position() {
      final scrollable = find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first;
      return tester.state<ScrollableState>(scrollable).position;
    }

    expect(position().pixels, 0);
    final firstId = (cubit.state as CategoryEditorReady).items.first.item.id;

    await tester.drag(find.text('ذكر أول'), const Offset(0, -160));
    await tester.pumpAndSettle();

    expect(position().pixels, greaterThan(0));
    expect((cubit.state as CategoryEditorReady).items.first.item.id, firstId);
  });

  testWidgets('save is disabled until the draft is valid and changed', (
    tester,
  ) async {
    final cubit = await pumpEditor(tester);

    expect(
      tester.widget<AppPressable>(
        find.byKey(const ValueKey('category_editor_save')),
      ),
      isNotNull,
    );
    expect((cubit.state as CategoryEditorReady).canSave, isFalse);

    cubit.updateName('أذكاري');
    cubit.addItem(const AzkarItem(id: '', text: 'ذكر خاص', targetCount: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('category_editor_save')));
    await tester.pumpAndSettle();

    expect(savedCalls, 1);
  });

  testWidgets('a second save tap while saving does not pop again', (
    tester,
  ) async {
    final cubit = await pumpEditor(tester);
    cubit.updateName('أذكاري');
    cubit.addItem(const AzkarItem(id: '', text: 'ذكر خاص', targetCount: 2));
    await tester.pumpAndSettle();

    final save = find.byKey(const ValueKey('category_editor_save'));
    await tester.tap(save);
    await tester.tap(save, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(savedCalls, 1);
  });

  testWidgets('a failed save shows an error and does not finish', (
    tester,
  ) async {
    final cubit = await pumpEditor(tester);
    cubit.updateName('أذكاري');
    cubit.addItem(const AzkarItem(id: '', text: 'ذكر خاص', targetCount: 2));
    await tester.pumpAndSettle();
    customRepository.writeFailure = const UnknownFailure();

    await tester.tap(find.byKey(const ValueKey('category_editor_save')));
    // Not pumpAndSettle: the header's underline sweep keeps scheduling
    // frames past the toast's auto-close, which would hide it before the
    // assertion.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }

    expect(find.text('حدث خطأ غير متوقع'), findsOneWidget);
    expect(savedCalls, 0);
    // Let the toast auto-close so no timer outlives the test.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('closing a dirty draft asks before discarding', (tester) async {
    final cubit = await pumpEditor(tester);
    cubit.updateName('أذكاري');
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('تجاهل التعديلات؟'), findsOneWidget);

    // The header X is the only way to stay now that the cancel button is gone.
    await tester.tap(find.byTooltip('استمرار'));
    await tester.pumpAndSettle();
    expect(backCalls, 0);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('تجاهل'));
    await tester.pumpAndSettle();

    expect(backCalls, 1);
  });

  testWidgets('a clean draft closes without asking', (tester) async {
    await pumpEditor(tester);

    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    expect(find.text('تجاهل التعديلات؟'), findsNothing);
    expect(backCalls, 1);
  });

  testWidgets('a failed load offers retry', (tester) async {
    adhkarRepository = FakeAdhkarRepository(
      categories: const [bundled],
      itemsFailure: const UnknownFailure(),
    );
    await pumpEditor(tester, categoryKey: 'sleep');

    expect(find.text('حدث خطأ'), findsOneWidget);

    await tester.tap(find.text('حاول مرة أخرى'));
    await tester.pump();

    expect(retryCalls, 1);
  });

  testWidgets('the editor meets tap-target guidelines', (tester) async {
    await pumpEditor(tester, categoryKey: 'sleep');

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });

  testWidgets('holds up at 200% text scale', (tester) async {
    await pumpEditor(
      tester,
      categoryKey: 'sleep',
      textScaler: const TextScaler.linear(2),
    );

    expect(find.text('تعديل القسم'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('category_editor_name_field')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
