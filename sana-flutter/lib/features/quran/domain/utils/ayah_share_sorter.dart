import 'package:sana/features/quran/domain/entities/ayah_share_item.dart';

/// Deduplicates and orders ayahs by canonical Mushaf order
/// (`surahNumber`, then `ayahNumber`, then `ayahUQNumber`).
abstract final class AyahShareSorter {
  AyahShareSorter._();

  static List<AyahShareItem> sortAndDeduplicate(List<AyahShareItem> items) {
    final seen = <int>{};
    final unique = <AyahShareItem>[];
    for (final item in items) {
      if (seen.add(item.ayahUQNumber)) {
        unique.add(item);
      }
    }
    unique.sort((a, b) {
      final surahCmp = a.surahNumber.compareTo(b.surahNumber);
      if (surahCmp != 0) return surahCmp;
      final ayahCmp = a.ayahNumber.compareTo(b.ayahNumber);
      if (ayahCmp != 0) return ayahCmp;
      return a.ayahUQNumber.compareTo(b.ayahUQNumber);
    });
    return List.unmodifiable(unique);
  }

  /// Groups consecutive items by surah so each surah section renders its own
  /// authentic banner header once.
  static List<List<AyahShareItem>> groupBySurah(List<AyahShareItem> items) {
    final sorted = sortAndDeduplicate(items);
    if (sorted.isEmpty) return const [];

    final groups = <List<AyahShareItem>>[];
    var current = <AyahShareItem>[sorted.first];
    for (var i = 1; i < sorted.length; i++) {
      if (sorted[i].surahNumber == current.first.surahNumber) {
        current.add(sorted[i]);
      } else {
        groups.add(List.unmodifiable(current));
        current = [sorted[i]];
      }
    }
    groups.add(List.unmodifiable(current));
    return List.unmodifiable(groups);
  }
}
