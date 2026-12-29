import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/share/name_of_allah_share_card.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  const sampleItem = NameOfAllahModel(
    id: 1,
    name: 'الأول',
    nameArabic: 'الأوَّلُ',
    meaning: 'الذي ليس قبله شيء',
    explanation: 'شرح تجريبي',
    quranEvidence: [
      NameEvidenceModel(
        text: 'هُوَ الْأَوَّلُ وَالْآخِرُ',
        source: 'سورة الحديد، الآية: 3',
        surahNumber: 57,
        ayahStart: 3,
        ayahEnd: 3,
      ),
    ],
    hadithEvidence: [],
    scholarlyStatements: [],
    relatedNames: [],
  );

  testWidgets('NameOfAllahShareCard renders Mushaf ayah delimiters cleanly', (
    tester,
  ) async {
    final layout = NameOfAllahShareCard.measure(sampleItem);
    expect(layout.fitsFrame, isTrue);

    await pumpApp(
      tester,
      FittedBox(
        child: NameOfAllahShareCard(
          item: sampleItem,
          fontSize: layout.fontSize,
          isDark: false,
        ),
      ),
    );

    expect(find.textContaining('٣'), findsOneWidget);
    expect(find.textContaining('\uFD3F'), findsNothing);
    expect(find.textContaining('\uFD3E'), findsNothing);
    expect(find.textContaining('ImageShareConstants'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
