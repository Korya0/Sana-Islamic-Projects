import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_counter_bar.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_item.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  const item = AzkarItem(
    id: 7,
    text: 'سبحان الله وبحمده',
    targetCount: 3,
    audioAsset: 'assets/audio/azkar/a.mp3',
  );

  var increments = 0;
  var copies = 0;
  var audioToggles = 0;

  Widget buildItem({int count = 0, bool isPlaying = false}) => Center(
    child: AdhkarReaderItem(
      item: item,
      index: 0,
      count: count,
      fontSize: AppSpacing.f24,
      isPlaying: isPlaying,
      onIncrement: () => increments++,
      onDecrement: () {},
      onReset: () {},
      onCopy: () => copies++,
      onToggleAudio: () => audioToggles++,
    ),
  );

  setUp(() {
    increments = 0;
    copies = 0;
    audioToggles = 0;
  });

  testWidgets('the card carries its own counter and actions', (tester) async {
    await pumpApp(tester, buildItem());

    expect(find.byType(AdhkarCounterBar), findsOneWidget);
    expect(find.byIcon(AppIcons.copy), findsOneWidget);
    expect(find.byIcon(AppIcons.play), findsOneWidget);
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
    expect(find.byType(AdhkarCounterBar), findsOneWidget);
  });

  testWidgets('playing audio swaps the action icon to pause', (tester) async {
    await pumpApp(tester, buildItem(isPlaying: true));

    expect(find.byIcon(AppIcons.pause), findsOneWidget);
    expect(find.byIcon(AppIcons.play), findsNothing);
  });
}
