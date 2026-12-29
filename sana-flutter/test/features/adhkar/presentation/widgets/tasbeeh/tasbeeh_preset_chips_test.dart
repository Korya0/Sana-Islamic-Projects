import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/animations/app_underline_sweep.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_preset_chips.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testWidgets('preset chips render without underline sweep', (tester) async {
    await pumpApp(
      tester,
      Center(child: TasbeehPresetChips(onPresetSelected: (_) {})),
    );

    expect(find.byType(TasbeehPresetChips), findsOneWidget);
    // The 3 preset chips should not use the underline sweep.
    expect(find.byType(AppUnderlineSweep), findsNothing);
  });
}
