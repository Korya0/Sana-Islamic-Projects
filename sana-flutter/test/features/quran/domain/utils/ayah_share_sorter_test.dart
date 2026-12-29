import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/quran/domain/entities/ayah_share_item.dart';
import 'package:sana/features/quran/domain/utils/ayah_share_sorter.dart';

void main() {
  AyahShareItem item({
    required int surah,
    required int ayah,
    required int uq,
    String name = 'سورة',
  }) => AyahShareItem(
    surahNumber: surah,
    surahName: name,
    ayahNumber: ayah,
    ayahUQNumber: uq,
    text: 'نص $uq',
  );

  group('AyahShareSorter', () {
    test('deduplicates and sorts by Mushaf order regardless of tap order', () {
      final result = AyahShareSorter.sortAndDeduplicate([
        item(surah: 2, ayah: 255, uq: 262),
        item(surah: 1, ayah: 2, uq: 2),
        item(surah: 1, ayah: 1, uq: 1),
        item(surah: 1, ayah: 2, uq: 2),
        item(surah: 2, ayah: 1, uq: 8),
      ]);

      expect(result.map((e) => e.ayahUQNumber).toList(), [1, 2, 8, 262]);
    });

    test('groups consecutive ayahs by surah', () {
      final groups = AyahShareSorter.groupBySurah([
        item(surah: 114, ayah: 1, uq: 6231, name: 'الناس'),
        item(surah: 112, ayah: 2, uq: 6223, name: 'الإخلاص'),
        item(surah: 112, ayah: 1, uq: 6222, name: 'الإخلاص'),
      ]);

      expect(groups.length, 2);
      expect(groups[0].map((e) => e.ayahNumber).toList(), [1, 2]);
      expect(groups[1].map((e) => e.ayahNumber).toList(), [1]);
    });

    test('returns empty list for empty input', () {
      expect(AyahShareSorter.sortAndDeduplicate(const []), isEmpty);
      expect(AyahShareSorter.groupBySurah(const []), isEmpty);
    });
  });
}
