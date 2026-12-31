import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/adhkar/data/constants/azkar_item_keys.dart';
import 'package:sana/features/adhkar/data/models/azkar_item_model.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';

void main() {
  group('AzkarItemModel quran fields', () {
    test('parses quran fields and defaults missing ones', () {
      final model = AzkarItemModel.fromJson(const {
        'id': 'hisn-001',
        'text': 'اللَّهُ لاَ إِلَهَ إِلاَّ هُوَ',
        'count': 1,
        'type': 'quran',
        'prefix': 'istiadha',
        'surah': 2,
        'surahName': 'البقرة',
        'ayahEnd': 255,
        'surahHeader': false,
      });

      expect(model.id, 'hisn-001');
      expect(model.type, AzkarItemType.quran);
      expect(model.prefix, AzkarItemPrefix.istiadha);
      expect(model.surahNumber, 2);
      expect(model.surahName, 'البقرة');
      expect(model.ayahEnd, 255);
      expect(model.showSurahHeader, isFalse);
    });

    test('plain dhikr omits quran fields in json', () {
      const model = AzkarItemModel(id: '1', text: 'ذكر', targetCount: 1);
      final json = model.toJson();

      expect(json.containsKey(AzkarItemKeys.typeField), isFalse);
      expect(json.containsKey(AzkarItemKeys.prefixField), isFalse);
      expect(json.containsKey(AzkarItemKeys.surahField), isFalse);
      expect(json.containsKey(AzkarItemKeys.surahNameField), isFalse);
      expect(json.containsKey(AzkarItemKeys.ayahEndField), isFalse);
      expect(json.containsKey(AzkarItemKeys.surahHeaderField), isFalse);
    });

    test('quran item round-trips through json', () {
      const model = AzkarItemModel(
        id: 'hisn-002',
        text: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
        targetCount: 3,
        type: AzkarItemType.quran,
        prefix: AzkarItemPrefix.bismillah,
        surahNumber: 112,
        surahName: 'الإخلاص',
        ayahEnd: 4,
        showSurahHeader: true,
      );

      final restored = AzkarItemModel.fromJson(model.toJson());
      expect(restored, model);
    });
  });
}
