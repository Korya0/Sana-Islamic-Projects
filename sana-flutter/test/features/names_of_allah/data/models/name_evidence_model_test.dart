import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';

void main() {
  group('NameEvidenceModel', () {
    test('parses structured Quran reference fields', () {
      final model = NameEvidenceModel.fromJson(const {
        'text': 'هُوَ الْأَوَّلُ وَالْآخِرُ',
        'source': 'سورة الحديد، الآية: 3',
        'surahNumber': 57,
        'ayahStart': 3,
        'ayahEnd': 3,
      });

      expect(model.text, 'هُوَ الْأَوَّلُ وَالْآخِرُ');
      expect(model.source, 'سورة الحديد، الآية: 3');
      expect(model.surahNumber, 57);
      expect(model.ayahStart, 3);
      expect(model.ayahEnd, 3);
      expect(model.hasStructuredQuranReference, isTrue);
    });

    test('falls back to null structured fields when missing', () {
      final model = NameEvidenceModel.fromJson(const {
        'text': 'نص',
        'source': 'مصدر',
      });

      expect(model.text, 'نص');
      expect(model.source, 'مصدر');
      expect(model.surahNumber, isNull);
      expect(model.ayahStart, isNull);
      expect(model.ayahEnd, isNull);
      expect(model.hasStructuredQuranReference, isFalse);
    });

    test('treats partial structured fields as unavailable', () {
      final model = NameEvidenceModel.fromJson(const {
        'text': 'نص',
        'source': 'مصدر',
        'surahNumber': 2,
        'ayahStart': 255,
      });

      expect(model.surahNumber, 2);
      expect(model.ayahStart, 255);
      expect(model.ayahEnd, isNull);
      expect(model.hasStructuredQuranReference, isFalse);
    });

    test('equality includes structured fields', () {
      const a = NameEvidenceModel(
        text: 'نص',
        source: 'مصدر',
        surahNumber: 1,
        ayahStart: 2,
        ayahEnd: 2,
      );
      const b = NameEvidenceModel(
        text: 'نص',
        source: 'مصدر',
        surahNumber: 1,
        ayahStart: 2,
        ayahEnd: 2,
      );
      const c = NameEvidenceModel(
        text: 'نص',
        source: 'مصدر',
        surahNumber: 1,
        ayahStart: 3,
        ayahEnd: 3,
      );

      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });
  });
}
