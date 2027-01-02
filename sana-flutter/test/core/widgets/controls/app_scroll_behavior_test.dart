import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/controls/app_scroll_behavior.dart';

void main() {
  group('AppScrollBehavior', () {
    test('supports touch mouse trackpad stylus drag devices', () {
      const behavior = AppScrollBehavior();
      expect(behavior.dragDevices, contains(PointerDeviceKind.touch));
      expect(behavior.dragDevices, contains(PointerDeviceKind.mouse));
      expect(behavior.dragDevices, contains(PointerDeviceKind.trackpad));
      expect(behavior.dragDevices, contains(PointerDeviceKind.stylus));
    });

    testWidgets('buildOverscrollIndicator returns child unchanged', (tester) async {
      const behavior = AppScrollBehavior();
      const child = Text('child');
      await tester.pumpWidget(const MaterialApp(home: child));

      final result = behavior.buildOverscrollIndicator(
        tester.element(find.text('child')),
        child,
        ScrollableDetails(direction: AxisDirection.down, controller: ScrollController()),
      );

      expect(result, same(child));
    });
  });
}
