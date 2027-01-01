import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_arrow_button.dart';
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
    title: 'Ø£Ø°ÙƒØ§Ø± Ø§Ù„Ù†ÙˆÙ…',
    cardTitle: 'Ø§Ù„Ù†ÙˆÙ…',
  );
  const bundledItems = [
    AzkarItem(id: '1', text: 'Ø°ÙƒØ± Ø£ÙˆÙ„', targetCount: 3),
    AzkarItem(id: '2', text: 'Ø°ÙƒØ± Ø«Ø§Ù†Ù', targetCount: 5),
  ];

  late FakeCustomAzkarRepository customRepository;
  late FakeAdhkarRepository adhkarRepository;

  setUp(() {
    customRepository = FakeCustomAzkarRepository();
    adhkarRepository = FakeAdhkarRepository(
      categories: const [bundled],
      itemsByKey: const {'sleep': bundledItems},
    );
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
          builder: (context, state) => const Scaffold(body: Text('Ù‡ÙˆÙ…')),
        ),
        GoRoute(
          path: '/editor',
          builder: (context, state) => BlocProvider<CategoryEditorCubit>.value(
            value: cubit,
            child: CategoryEditorView(),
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

    expect(find.text('Ù‚Ø³Ù… Ø¬Ø¯ÙŠØ¯'), findsOneWidget);
    expect(find.text('Ø§Ø³Ù… Ù‚Ø³Ù… Ø§Ù„Ø£Ø°ÙƒØ§Ø± *'), findsOneWidget);
    expect(find.text('Ø¥Ø¶Ø§ÙØ© Ø°ÙƒØ±'), findsOneWidget);
    expect(find.text('Ø£Ø¶Ù Ø°ÙƒØ±Ù‹Ø§ ÙˆØ§Ø­Ø¯Ù‹Ø§ Ø¹Ù„Ù‰ Ø§Ù„Ø£Ù‚Ù„'), findsOneWidget);
  });

  testWidgets('typing the name updates the draft', (tester) async {
    final cubit = await pumpEditor(tester);

    await tester.enterText(
      find.byKey(const ValueKey('category_editor_name_field')),
      'Ø£Ø°ÙƒØ§Ø±ÙŠ',
    );
    await tester.pump();

    expect((cubit.state as CategoryEditorReady).name, 'Ø£Ø°ÙƒØ§Ø±ÙŠ');
  });

  testWidgets('a short name shows its live message', (tester) async {
    await pumpEditor(tester);

    await tester.enterText(
      find.byKey(const ValueKey('category_editor_name_field')),
      'Ø³Ø¨',
    );
    await tester.pump();

    expect(find.text('Ø§ÙƒØªØ¨ 3 Ø­Ø±ÙˆÙ Ø¹Ø±Ø¨ÙŠØ© Ø¹Ù„Ù‰ Ø§Ù„Ø£Ù‚Ù„'), findsOneWidget);
  });

  testWidgets('a duplicate name shows its message', (tester) async {
    await pumpEditor(tester);

    await tester.enterText(
      find.byKey(const ValueKey('category_editor_name_field')),
      'Ø£Ø°ÙƒØ§Ø± Ø§Ù„Ù†ÙˆÙ…',
    );
    await tester.pump();

    expect(find.text('Ø§Ù„Ø§Ø³Ù… Ø¯Ù‡ Ù…ÙˆØ¬ÙˆØ¯ Ø¨Ø§Ù„ÙØ¹Ù„'), findsOneWidget);
  });

  testWidgets('add action opens the zikr form', (tester) async {
    await pumpEditor(tester);

    await tester.tap(find.byKey(const ValueKey('category_editor_add_item')));
    await tester.pumpAndSettle();

    expect(find.byType(EditableText), findsAtLeastNWidgets(3));
  });

  testWidgets('edit action opens the zikr form with item text', (tester) async {
    final cubit = await pumpEditor(tester);
    cubit.addItem(const AzkarItem(id: '1', text: 'Ø°ÙƒØ± Ù…Ø¶Ø§Ù', targetCount: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('editor_item_actions')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editor_item_edit_action')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widgetList<EditableText>(find.byType(EditableText))
          .any((w) => w.controller.text == 'Ø°ÙƒØ± Ù…Ø¶Ø§Ù'),
      isTrue,
    );
  });

  testWidgets('remove deletes the item from the draft', (tester) async {
    final cubit = await pumpEditor(tester);
    cubit.addItem(const AzkarItem(id: '', text: 'Ø°ÙƒØ± Ù…Ø¶Ø§Ù', targetCount: 2));
    cubit.addItem(const AzkarItem(id: '', text: 'Ø°ÙƒØ± Ø«Ø§Ù†Ù', targetCount: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('editor_item_actions')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editor_item_remove_action')));
    await tester.pumpAndSettle();

    expect((cubit.state as CategoryEditorReady).items, hasLength(1));
    expect(
      (cubit.state as CategoryEditorReady).items.single.item.text,
      'Ø°ÙƒØ± Ø«Ø§Ù†Ù',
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
    expect(find.text('ØªØ¹Ø¯ÙŠÙ„ Ø§Ù„Ù‚Ø³Ù…'), findsOneWidget);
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
      cubit.addItem(AzkarItem(id: '', text: 'Ø°ÙƒØ± Ø±Ù‚Ù… $i', targetCount: 2));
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

    await tester.drag(find.text('Ø°ÙƒØ± Ø£ÙˆÙ„'), const Offset(0, -160));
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

    cubit.updateName('Ø£Ø°ÙƒØ§Ø±ÙŠ');
    cubit.addItem(const AzkarItem(id: '', text: 'Ø°ÙƒØ± Ø®Ø§Øµ', targetCount: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('category_editor_save')));
    await tester.pumpAndSettle();

    expect((cubit.state as CategoryEditorReady).isDirty, isFalse);
  });

  testWidgets('a second save tap while saving does not pop again', (
    tester,
  ) async {
    final cubit = await pumpEditor(tester);
    cubit.updateName('Ø£Ø°ÙƒØ§Ø±ÙŠ');
    cubit.addItem(const AzkarItem(id: '', text: 'Ø°ÙƒØ± Ø®Ø§Øµ', targetCount: 2));
    await tester.pumpAndSettle();

    final save = find.byKey(const ValueKey('category_editor_save'));
    await tester.tap(save);
    await tester.tap(save, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect((cubit.state as CategoryEditorReady).isDirty, isFalse);
  });

  testWidgets('a failed save shows an error and does not finish', (
    tester,
  ) async {
    final cubit = await pumpEditor(tester);
    cubit.updateName('Ø£Ø°ÙƒØ§Ø±ÙŠ');
    cubit.addItem(const AzkarItem(id: '', text: 'Ø°ÙƒØ± Ø®Ø§Øµ', targetCount: 2));
    await tester.pumpAndSettle();
    customRepository.writeFailure = const UnknownFailure();

    await tester.tap(find.byKey(const ValueKey('category_editor_save')));
    // Not pumpAndSettle: the header's underline sweep keeps scheduling
    // frames past the toast's auto-close, which would hide it before the
    // assertion.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }

    expect(find.text('Ø­Ø¯Ø« Ø®Ø·Ø£ ØºÙŠØ± Ù…ØªÙˆÙ‚Ø¹'), findsOneWidget);
    // Let the toast auto-close so no timer outlives the test.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('closing a dirty draft asks before discarding', (tester) async {
    final cubit = await pumpEditor(tester);
    cubit.updateName('Ø£Ø°ÙƒØ§Ø±ÙŠ');
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('ØªØ¬Ø§Ù‡Ù„ Ø§Ù„ØªØ¹Ø¯ÙŠÙ„Ø§ØªØŸ'), findsOneWidget);

    // The header X is the only way to stay now that the cancel button is gone.
    await tester.tap(find.byTooltip('Ø§Ø³ØªÙ…Ø±Ø§Ø±'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('ØªØ¬Ø§Ù‡Ù„'));
    await tester.pumpAndSettle();
  });

  testWidgets('a clean draft closes without asking', (tester) async {
    await pumpEditor(tester);

    await tester.tap(find.byType(AppArrowButton));
    await tester.pumpAndSettle();

    expect(find.text('ØªØ¬Ø§Ù‡Ù„ Ø§Ù„ØªØ¹Ø¯ÙŠÙ„Ø§ØªØŸ'), findsNothing);
  });

  testWidgets('a failed load offers retry', (tester) async {
    adhkarRepository = FakeAdhkarRepository(
      categories: const [bundled],
      itemsFailure: const UnknownFailure(),
    );
    await pumpEditor(tester, categoryKey: 'sleep');

    expect(find.text('Ø­Ø¯Ø« Ø®Ø·Ø£'), findsOneWidget);

    await tester.tap(find.text('Ø­Ø§ÙˆÙ„ Ù…Ø±Ø© Ø£Ø®Ø±Ù‰'));
    await tester.pump();

    expect(find.text('Ø­Ø¯Ø« Ø®Ø·Ø£'), findsNothing);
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

    expect(find.text('ØªØ¹Ø¯ÙŠÙ„ Ø§Ù„Ù‚Ø³Ù…'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('category_editor_name_field')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

