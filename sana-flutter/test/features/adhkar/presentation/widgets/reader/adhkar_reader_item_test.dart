import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_tap.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_item.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  const item = AzkarItem(id: '7', text: 'سبحان الله وبحمده', targetCount: 3);

  var increments = 0;

  Widget buildItem({int count = 0}) => Center(
    child: AdhkarReaderItem(
      item: item,
      index: 0,
      count: count,
      fontSize: AppSpacing.f24,
      onIncrement: () => increments++,
      onDecrement: () {},
      onReset: () {},
    ),
  );

  setUp(() {
    increments = 0;
  });

  testWidgets('the card carries its own counter and actions', (tester) async {
    await pumpApp(tester, buildItem(count: 1));

    expect(find.byType(AdhkarCounterTap), findsOneWidget);
    expect(find.byKey(const ValueKey('adhkar_reset_0')), findsOneWidget);
    expect(find.byKey(const ValueKey('adhkar_decrement_0')), findsOneWidget);
    expect(find.byIcon(AppIcons.moreVertical), findsNothing);
    expect(find.byIcon(AppIcons.copy), findsNothing);
    expect(find.byIcon(AppIcons.share), findsNothing);
  });

  testWidgets('tapping the body counts the item', (tester) async {
    await pumpApp(tester, buildItem());

    await tester.tap(find.text('سبحان الله وبحمده'));

    expect(increments, 1);
  });

  testWidgets('a completed card is dimmed and keeps its actions', (
    tester,
  ) async {
    await pumpApp(tester, buildItem(count: 3));

    final fade = tester.widget<AnimatedOpacity>(
      find.byType(AnimatedOpacity).first,
    );
    expect(fade.opacity, AppConstants.half50);
    expect(find.byType(AdhkarCounterTap), findsOneWidget);
  });
}
