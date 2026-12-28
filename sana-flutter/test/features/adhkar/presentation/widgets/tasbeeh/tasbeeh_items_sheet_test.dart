import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_items_sheet.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  const items = [
    TasbeehItem(id: 1, text: 'سبحان الله', count: 4),
    TasbeehItem(id: 2, text: 'الحمد لله'),
  ];
  late List<TasbeehItem> selected;
  late List<TasbeehItem> edited;
  late List<TasbeehItem> deleted;
  late int createRequests;

  setUp(() {
    selected = [];
    edited = [];
    deleted = [];
    createRequests = 0;
  });

  Future<void> pumpSheet(
    WidgetTester tester, {
    List<TasbeehItem> list = items,
  }) {
    return pumpApp(
      tester,
      Scaffold(
        body: TasbeehItemsSheet(
          items: list,
          selectedId: 1,
          onSelect: selected.add,
          onEdit: edited.add,
          onDelete: deleted.add,
          onCreate: () => createRequests++,
        ),
      ),
    );
  }

  testWidgets('lists every saved item with its count', (tester) async {
    await pumpSheet(tester);

    expect(find.text('سبحان الله'), findsOneWidget);
    expect(find.text('الحمد لله'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('the selected item is marked for screen readers', (tester) async {
    await pumpSheet(tester);

    final selectedTile = tester.widget<Semantics>(
      find.byKey(const ValueKey('tasbeeh_item_selected_1')),
    );
    final otherTile = tester.widget<Semantics>(
      find.byKey(const ValueKey('tasbeeh_item_selected_2')),
    );

    expect(selectedTile.properties.selected, isTrue);
    expect(otherTile.properties.selected, isFalse);
  });

  testWidgets('selection changes only the text color', (tester) async {
    await pumpSheet(tester);

    final selectedStyle = tester.widget<Text>(find.text('سبحان الله')).style;
    final otherStyle = tester.widget<Text>(find.text('الحمد لله')).style;

    expect(selectedStyle?.color, isNotNull);
    expect(selectedStyle?.color, isNot(otherStyle?.color));
  });

  testWidgets('tapping an item reports it for selection', (tester) async {
    await pumpSheet(tester);

    await tester.tap(find.text('الحمد لله'));
    await tester.pump();

    expect(selected.single.id, 2);
  });

  testWidgets('create action stays below the list and opens creation', (
    tester,
  ) async {
    await pumpSheet(tester);

    expect(find.text('إنشاء سبحة'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tasbeeh_items_create')));
    await tester.pump();

    expect(createRequests, 1);
    expect(selected, isEmpty);
  });

  testWidgets('item menu edits or deletes without selecting the item', (
    tester,
  ) async {
    await pumpSheet(tester);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_item_actions_1')));
    await tester.pumpAndSettle();
    expect(find.text('تعديل'), findsOneWidget);
    expect(find.text('حذف'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tasbeeh_item_menu_edit')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('tasbeeh_item_actions_2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tasbeeh_item_menu_delete')));
    await tester.pumpAndSettle();

    expect(edited.single.id, 1);
    expect(deleted.single.id, 2);
    expect(selected, isEmpty, reason: 'icon taps do not select the tile');
  });

  testWidgets('empty list shows the empty state', (tester) async {
    await pumpSheet(tester, list: const []);

    expect(find.text('لا توجد سبح محفوظة'), findsOneWidget);
    expect(find.text('إنشاء سبحة'), findsOneWidget);
  });
}
