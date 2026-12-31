import 'package:sana/features/adhkar/data/constants/azkar_item_keys.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';

/// Manual JSON mapping for one `assets/json/azkar/items.json` item.
class AzkarItemModel extends AzkarItem {
  const AzkarItemModel({
    required super.id,
    required super.text,
    required super.targetCount,
    super.type,
    super.prefix,
    super.surahNumber,
    super.surahName,
    super.ayahEnd,
    super.showSurahHeader,
  });

  factory AzkarItemModel.fromJson(Map<String, dynamic> json) {
    final count = json[AzkarItemKeys.countField];
    final surah = json[AzkarItemKeys.surahField];
    final ayahEnd = json[AzkarItemKeys.ayahEndField];
    return AzkarItemModel(
      id: json[AzkarItemKeys.idField] as String,
      text: json[AzkarItemKeys.textField] as String,
      targetCount: count is num ? count.toInt() : 1,
      type: AzkarItemType.fromKey(json[AzkarItemKeys.typeField] as String?),
      prefix: AzkarItemPrefix.fromKey(
        json[AzkarItemKeys.prefixField] as String?,
      ),
      surahNumber: surah is num ? surah.toInt() : null,
      surahName: json[AzkarItemKeys.surahNameField] as String?,
      ayahEnd: ayahEnd is num ? ayahEnd.toInt() : null,
      showSurahHeader: json[AzkarItemKeys.surahHeaderField] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    AzkarItemKeys.idField: id,
    AzkarItemKeys.textField: text,
    AzkarItemKeys.countField: targetCount,
    if (type != AzkarItemType.dhikr) AzkarItemKeys.typeField: type.name,
    if (prefix != AzkarItemPrefix.none) AzkarItemKeys.prefixField: prefix.name,
    if (surahNumber != null) AzkarItemKeys.surahField: surahNumber,
    if (surahName != null) AzkarItemKeys.surahNameField: surahName,
    if (ayahEnd != null) AzkarItemKeys.ayahEndField: ayahEnd,
    if (showSurahHeader) AzkarItemKeys.surahHeaderField: showSurahHeader,
  };
}
