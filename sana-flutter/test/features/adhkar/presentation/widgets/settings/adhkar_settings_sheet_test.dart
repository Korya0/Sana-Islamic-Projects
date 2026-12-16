import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/presentation/widgets/settings/adhkar_settings_sheet.dart';

import '../../../../../helpers/pump_app.dart';

const _previewText = 'سبحان الله وبحمده، سبحان الله العظيم';

void main() {
  late List<ReadingSettings> changes;

  setUp(() => changes = []);
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  Future<void> pumpSheet(WidgetTester tester, {ReadingSettings? settings}) {
    return pumpApp(
      tester,
      Scaffold(
        body: AdhkarSettingsSheet(
          settings: settings ?? const ReadingSettings.defaults(),
          onChanged: changes.add,
        ),
      ),
    );
  }

  Switch hapticsSwitch(WidgetTester tester) => tester.widget<Switch>(
    find.byKey(const ValueKey('adhkar_haptics_toggle')),
  );

  Switch volumeSwitch(WidgetTester tester) =>
      tester.widget<Switch>(find.byKey(const ValueKey('adhkar_volume_toggle')));

  double previewFontSize(WidgetTester tester) =>
      tester.widget<Text>(find.text(_previewText)).style!.fontSize!;

  testWidgets('shows the saved toggles and the preview at the saved step', (
    tester,
  ) async {
    await pumpSheet(
      tester,
      settings: const ReadingSettings(
        fontSizeStep: 0,
        hapticsEnabled: false,
        volumeCountingEnabled: false,
      ),
    );

    expect(hapticsSwitch(tester).value, isFalse);
    expect(volumeSwitch(tester).value, isFalse);
    expect(previewFontSize(tester), AppSpacing.adhkarReadingFontSizes[0]);
  });

  testWidgets('toggling haptics reports the change', (tester) async {
    await pumpSheet(tester);

    await tester.tap(find.byKey(const ValueKey('adhkar_haptics_toggle')));
    await tester.pumpAndSettle();

    expect(changes.single.hapticsEnabled, isFalse);
  });

  testWidgets('toggling volume counting reports the change', (tester) async {
    await pumpSheet(tester);

    await tester.tap(find.byKey(const ValueKey('adhkar_volume_toggle')));
    await tester.pumpAndSettle();

    // Off by default: the first tap turns it on.
    expect(changes.single.volumeCountingEnabled, isTrue);
  });

  testWidgets('volume counting is disabled off Android with an explanation', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await pumpSheet(tester);

    expect(volumeSwitch(tester).onChanged, isNull);
    expect(
      find.text('العدّ بأزرار الصوت متاح على أندرويد فقط'),
      findsOneWidget,
    );

    // Reset before the test ends: the binding checks invariants first.
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets(
    'moving the font slider updates the preview and reports on release',
    (tester) async {
      await pumpSheet(tester);
      final slider = tester.widget<Slider>(find.byType(Slider));

      slider.onChanged!(4);
      await tester.pumpAndSettle();

      expect(previewFontSize(tester), AppSpacing.adhkarReadingFontSizes[4]);
      expect(changes, isEmpty);

      slider.onChangeEnd!(4);
      await tester.pumpAndSettle();

      expect(changes.single.fontSizeStep, 4);
    },
  );
}
