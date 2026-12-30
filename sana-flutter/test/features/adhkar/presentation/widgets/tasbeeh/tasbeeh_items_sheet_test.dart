import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_items_sheet.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  const items = [
    TasbeehItem(id: 1, text: 'Ø³Ø¨Ø­Ø§Ù† Ø§Ù„Ù„Ù‡', count: 4),
    TasbeehItem(id: 2, text: 'Ø§Ù„Ø­Ù…Ø¯ Ù„Ù„Ù‡'),
  ];
  late List<TasbeehItem> selected;
  late List<TasbeehItem> edited;
  late List<TasbeehItem> deleted;

  setUp(() {
    selected = [];
    edited = [];
    deleted = [];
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
        ),
      ),
    );
  }

  testWidgets('lists every saved item with its count', (tester) async {
    await pumpSheet(tester);

    expect(find.text('Ø³Ø¨Ø­Ø§Ù† Ø§Ù„Ù„Ù‡'), findsOneWidget);
    expect(find.text('Ø§Ù„Ø­Ù…Ø¯ Ù„Ù„Ù‡'), findsOneWidget);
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

    final selectedStyle = tester
        .widget<Text>(find.text('Ø³Ø¨Ø­Ø§Ù† Ø§Ù„Ù„Ù‡'))
        .style;
    final otherStyle = tester
        .widget<Text>(find.text('Ø§Ù„Ø­Ù…Ø¯ Ù„Ù„Ù‡'))
        .style;

    expect(selectedStyle?.color, isNotNull);
    expect(selectedStyle?.color, isNot(otherStyle?.color));
  });

  testWidgets('tapping an item reports it for selection', (tester) async {
    await pumpSheet(tester);

    await tester.tap(find.text('Ø§Ù„Ø­Ù…Ø¯ Ù„Ù„Ù‡'));
    await tester.pump();

    expect(selected.single.id, 2);
  });

  testWidgets('the actions button opens the edit and delete sheet', (
    tester,
  ) async {
    await pumpSheet(tester);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_item_actions_1')));
    await tester.pumpAndSettle();

    expect(find.text('Ø³Ø¨Ø­Ø§Ù† Ø§Ù„Ù„Ù‡'), findsOneWidget);
    expect(find.text('Ø®ÙŠØ§Ø±Ø§Øª'), findsOneWidget);
    expect(find.text('ØªØ¹Ø¯ÙŠÙ„'), findsOneWidget);
    expect(find.text('Ø­Ø°Ù'), findsOneWidget);
    expect(
      selected,
      isEmpty,
      reason: 'opening actions does not select the item',
    );
  });

  testWidgets('edit and delete actions report their item', (tester) async {
    await pumpSheet(tester);

    await tester.tap(find.byKey(const ValueKey('tasbeeh_item_actions_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tasbeeh_item_edit_action')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('tasbeeh_item_actions_2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tasbeeh_item_delete_action')));
    await tester.pumpAndSettle();

    expect(edited.single.id, 1);
    expect(deleted.single.id, 2);
    expect(selected, isEmpty, reason: 'icon taps do not select the tile');
  });

  testWidgets('empty list shows the empty state', (tester) async {
    await pumpSheet(tester, list: const []);

    expect(find.text('Ù„Ø§ ØªÙˆØ¬Ø¯ Ø³Ø¨Ø­ Ù…Ø­ÙÙˆØ¸Ø©'), findsOneWidget);
  });
}
