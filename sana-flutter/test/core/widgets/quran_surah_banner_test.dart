import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/quran_surah_banner.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('QuranSurahBanner', () {
    testWidgets('renders surah number and banner', (tester) async {
      await pumpApp(
        tester,
        const QuranSurahBanner(
          surahNumber: 1,
          bannerColor: Colors.green,
          nameColor: Colors.white,
        ),
      );

      expect(find.text('1'), findsOneWidget);
      expect(find.byType(QuranSurahBanner), findsOneWidget);
    });
  });
}
