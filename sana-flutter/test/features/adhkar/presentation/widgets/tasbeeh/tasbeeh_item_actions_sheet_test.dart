import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/l10n/generated/app_localizations.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_item_actions_sheet.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testWidgets('TasbeehItemActionsSheet uses generic options title', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Builder(
        builder: (context) => AppPressable(
          onPressed: () =>
              TasbeehItemActionsSheet.show(context, itemText: 'tasbeeh text'),
          child: const Text('open'),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(TasbeehItemActionsSheet)),
    );

    expect(find.text(l10n.adhkarOptions), findsOneWidget);
    expect(find.text('tasbeeh text'), findsNothing);
  });
}
