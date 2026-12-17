import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/theme/icons/app_icons.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(AppInitializer.initialize);

  testWidgets('the reminder sheet opens, toggles, and discards cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.morning).first);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('reader_menu_reminder')));
    await tester.pumpAndSettle();

    // The sheet is up with every weekday selected by default.
    expect(find.text('التذكير'), findsOneWidget);
    expect(find.text('لم يُحدد'), findsNWidgets(2)); // morning + evening rows
    expect(
      find.byKey(const ValueKey('reminder_weekday_morning_1')),
      findsOneWidget,
    );

    // Toggling a weekday is a local draft change.
    await tester.tap(find.byKey(const ValueKey('reminder_weekday_morning_1')));
    await tester.pumpAndSettle();

    // Closing a dirty draft asks first; discarding closes the sheet.
    await tester.tap(find.byIcon(AppIcons.close).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تجاهل'));
    await tester.pumpAndSettle();

    expect(find.text('التذكير'), findsNothing);
  });

  testWidgets('the notification service answers on this device', (
    tester,
  ) async {
    final service = getIt<NotificationService>();
    await service.ensureInitialized();

    expect(await service.areEnabled(), isA<bool>());
    expect(await service.canScheduleExactAlarms(), isA<bool>());
    // The native battery-optimization channel is wired.
    expect(await service.isBatteryOptimizationExempt(), isA<bool>());
  });
}
