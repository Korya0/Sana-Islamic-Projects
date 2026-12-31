/// Whether an [AzkarItem] is plain dhikr text or Quranic text.
enum AzkarItemType {
  dhikr,
  quran;

  static const String _quranValue = 'quran';

  static AzkarItemType fromKey(String? key) =>
      key == _quranValue ? AzkarItemType.quran : AzkarItemType.dhikr;
}

/// The opening a Quranic [AzkarItem] was prefixed with in the source.
enum AzkarItemPrefix {
  none,
  bismillah,
  istiadha;

  static const String bismillahValue = 'bismillah';
  static const String istiadhaValue = 'istiadha';

  static AzkarItemPrefix fromKey(String? key) => switch (key) {
    bismillahValue => AzkarItemPrefix.bismillah,
    istiadhaValue => AzkarItemPrefix.istiadha,
    _ => AzkarItemPrefix.none,
  };
}

/// One zikr inside an [AzkarCategory] (spec Parts 1, 6, 7).
class AzkarItem {
  const AzkarItem({
    required this.id,
    required this.text,
    required this.targetCount,
    this.type = AzkarItemType.dhikr,
    this.prefix = AzkarItemPrefix.none,
    this.surahNumber,
    this.surahName,
    this.ayahEnd,
    this.showSurahHeader = false,
  });

  /// Globally unique bundled id, e.g. `hisn-001` (Azkary string ids).
  final String id;

  /// Stored text, rendered unchanged (presentation lives in the data).
  final String text;

  /// Repetitions needed to complete this item in a reading session.
  final int targetCount;

  /// Dhikr or Quranic text, so the reader can style Quran distinctly.
  final AzkarItemType type;

  /// Opening (basmala/istiadha) separated from [text] for Quran items.
  final AzkarItemPrefix prefix;

  /// Surah number when [type] is Quran, for the header/reference.
  final int? surahNumber;

  /// Surah name when [type] is Quran, for the reader header.
  final String? surahName;

  /// Last ayah number shown as an end ornament for a Quran item.
  final int? ayahEnd;

  /// Whether to render a surah-name banner (full-surah items).
  final bool showSurahHeader;

  AzkarItem copyWith({
    String? text,
    int? targetCount,
    AzkarItemType? type,
    AzkarItemPrefix? prefix,
    int? Function()? surahNumber,
    String? Function()? surahName,
    int? Function()? ayahEnd,
    bool? showSurahHeader,
  }) => AzkarItem(
    id: id,
    text: text ?? this.text,
    targetCount: targetCount ?? this.targetCount,
    type: type ?? this.type,
    prefix: prefix ?? this.prefix,
    surahNumber: surahNumber == null ? this.surahNumber : surahNumber(),
    surahName: surahName == null ? this.surahName : surahName(),
    ayahEnd: ayahEnd == null ? this.ayahEnd : ayahEnd(),
    showSurahHeader: showSurahHeader ?? this.showSurahHeader,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AzkarItem &&
          other.id == id &&
          other.text == text &&
          other.targetCount == targetCount &&
          other.type == type &&
          other.prefix == prefix &&
          other.surahNumber == surahNumber &&
          other.surahName == surahName &&
          other.ayahEnd == ayahEnd &&
          other.showSurahHeader == showSurahHeader;

  @override
  int get hashCode => Object.hash(
    id,
    text,
    targetCount,
    type,
    prefix,
    surahNumber,
    surahName,
    ayahEnd,
    showSurahHeader,
  );

  @override
  String toString() => 'AzkarItem(id: $id, targetCount: $targetCount)';
}
