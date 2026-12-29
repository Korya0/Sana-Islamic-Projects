import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/core/widgets/quran/quran_surah_banner.dart';
import 'package:sana/features/adhkar/presentation/widgets/reader/adhkar_reader_item.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  group('AdhkarReaderItem quran', () {
    testWidgets('renders quran ayah end marker and istiadha prefix', (
      tester,
    ) async {
      await pumpApp(
        tester,
        SingleChildScrollView(
          child: AdhkarReaderItem(
            item: const AzkarItem(
              id: 14,
              text: '╪º┘ä┘ä┘Ä┘æ┘ç┘Å ┘ä╪º┘Ä ╪Ñ┘É┘ä┘Ä┘ç┘Ä ╪Ñ┘É┘ä╪º┘Ä┘æ ┘ç┘Å┘ê┘Ä',
              targetCount: 1,
              type: AzkarItemType.quran,
              prefix: AzkarItemPrefix.istiadha,
              surahNumber: 2,
              ayahEnd: 255,
            ),
            index: 0,
            count: 0,
            fontSize: 24,
            onIncrement: () {},
            onDecrement: () {},
            onReset: () {},
          ),
        ),
      );

      expect(find.textContaining('┘ó┘Ñ┘Ñ'), findsOneWidget);
      expect(find.textContaining('∩┤┐'), findsNothing);
      expect(find.textContaining('∩┤╛'), findsNothing);
      expect(
        find.text('╪ú┘Ä╪╣┘Å┘ê╪░┘Å ╪¿┘É╪º┘ä┘ä┘Ä┘æ┘ç┘É ┘à┘É┘å┘Ä ╪º┘ä╪┤┘Ä┘æ┘è╪╖┘Ä╪º┘å┘É ╪º┘ä╪▒┘Ä┘æ╪¼┘É┘è┘à┘É'),
        findsOneWidget,
      );
      expect(find.byType(QuranSurahBanner), findsOneWidget);
    });
  });
}