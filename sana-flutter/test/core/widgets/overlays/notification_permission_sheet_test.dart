import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/overlays/notification_permission_sheet.dart';

import '../../../helpers/pump_app.dart';

void main() {
  Widget buildContent({
    required bool permissionGranted,
    required bool exactAlarmsAvailable,
    required bool batteryExempt,
    bool permissionRequested = false,
    bool permissionFinalDenial = false,
  }) => Scaffold(
    body: NotificationPermissionContent(
      permissionGranted: permissionGranted,
      permissionRequested: permissionRequested,
      permissionFinalDenial: permissionFinalDenial,
      exactAlarmsAvailable: exactAlarmsAvailable,
      batteryExempt: batteryExempt,
      onRequestPermission: () {},
      onOpenSettings: () {},
      onRequestExactAlarms: () {},
      onRequestBatteryExemption: () {},
    ),
  );

  testWidgets('shows only notifications step when notifications denied', (
    tester,
  ) async {
    await pumpApp(
      tester,
      buildContent(
        permissionGranted: false,
        exactAlarmsAvailable: false,
        batteryExempt: false,
      ),
    );

    expect(
      find.text('الإشعارات محظورة؛ فعّلها عشان يوصلك التذكير.'),
      findsOneWidget,
    );
    expect(find.text('صلاحية المنبهات الدقيقة مش مفعّلة.'), findsNothing);
    expect(
      find.text('استثناء البطارية بيخلّي التذكير يشتغل في الخلفية.'),
      findsNothing,
    );
  });

  testWidgets('shows only exact alarms step after notifications granted', (
    tester,
  ) async {
    await pumpApp(
      tester,
      buildContent(
        permissionGranted: true,
        exactAlarmsAvailable: false,
        batteryExempt: false,
      ),
    );

    expect(find.text('صلاحية المنبهات الدقيقة مش مفعّلة.'), findsOneWidget);
    expect(
      find.text('الإشعارات محظورة؛ فعّلها عشان يوصلك التذكير.'),
      findsNothing,
    );
    expect(
      find.text('استثناء البطارية بيخلّي التذكير يشتغل في الخلفية.'),
      findsNothing,
    );
  });

  testWidgets('shows only battery step after notifications and alarms', (
    tester,
  ) async {
    await pumpApp(
      tester,
      buildContent(
        permissionGranted: true,
        exactAlarmsAvailable: true,
        batteryExempt: false,
      ),
    );

    expect(
      find.text('استثناء البطارية بيخلّي التذكير يشتغل في الخلفية.'),
      findsOneWidget,
    );
    expect(find.text('صلاحية المنبهات الدقيقة مش مفعّلة.'), findsNothing);
    expect(
      find.text('الإشعارات محظورة؛ فعّلها عشان يوصلك التذكير.'),
      findsNothing,
    );
  });
}
