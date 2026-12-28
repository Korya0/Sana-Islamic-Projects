import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('screen error stacks its header and keeps retry below it', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => AppStateContent.error(
            context,
            title: 'عنوان الخطأ',
            retryLabel: 'إعادة المحاولة',
            onRetry: () {},
          ),
        ),
      ),
    );

    final icon = tester.getRect(find.byIcon(AppIcons.error));
    final title = tester.getRect(find.text('عنوان الخطأ'));
    final retry = tester.getRect(find.text('إعادة المحاولة'));

    expect(icon.bottom, lessThan(title.top));
    expect(retry.top, greaterThan(title.bottom + AppSpacing.s48));
    expect(
      tester.getRect(find.byType(Scaffold)).bottom - retry.bottom,
      lessThan(AppSpacing.s48),
    );
    expect(find.byType(Scrollable), findsNothing);
  });

  testWidgets('screen error fits a short viewport without adding scrolling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 240);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpApp(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => AppStateContent.error(
            context,
            title: 'عنوان الخطأ',
            retryLabel: 'إعادة المحاولة',
            onRetry: () {},
          ),
        ),
      ),
    );

    expect(find.text('إعادة المحاولة'), findsOneWidget);
    expect(find.byType(Scrollable), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact states also stack their icon above the title', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Scaffold(
        body: AppStateContent(
          icon: AppIcons.error,
          title: 'عنوان الحالة',
          buttonLabel: 'إجراء',
          onPressed: _noop,
          variant: AppStateVariant.inline,
        ),
      ),
    );

    final icon = tester.getRect(find.byIcon(AppIcons.error));
    final title = tester.getRect(find.text('عنوان الحالة'));
    final action = tester.getRect(find.text('إجراء'));

    expect(icon.bottom, lessThan(title.top));
    expect(action.top, greaterThan(title.bottom));
  });
}

void _noop() {}
