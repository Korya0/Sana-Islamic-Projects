import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/adhkar/presentation/widgets/share/adhkar_dhikr_share_card.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  group('AdhkarDhikrShareCard', () {
    testWidgets('renders dhikr text for light and dark modes', (tester) async {
      const text = 'سبحان الله';

      await pumpApp(
        tester,
        const SingleChildScrollView(
          child: AdhkarDhikrShareCard(text: text, fontSize: 40, isDark: false),
        ),
      );

      expect(find.text(text), findsOneWidget);

      await pumpApp(
        tester,
        const SingleChildScrollView(
          child: AdhkarDhikrShareCard(text: text, fontSize: 40, isDark: true),
        ),
      );

      expect(find.text(text), findsOneWidget);
    });
  });
}
