import 'package:sana/features/adhkar/data/constants/azkar_content_keys.dart';
import 'package:sana/features/adhkar/data/models/azkar_item_model.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_surah.dart';

/// One Quranic dua inside a surah of `assets/json/azkar/quran_duas.json`.
class QuranDuaModel {
  const QuranDuaModel({
    required this.id,
    required this.ayahs,
    required this.text,
  });

  final String id;
  final String ayahs;
  final String text;

  factory QuranDuaModel.fromJson(Map<String, dynamic> json) => QuranDuaModel(
    id: json[AzkarQuranKeys.idField] as String,
    ayahs: json[AzkarQuranKeys.ayahsField] as String,
    text: json[AzkarQuranKeys.textField] as String,
  );

  AzkarItemModel toItem({required int surahNumber, required String surahName}) =>
      AzkarItemModel(
        id: id,
        text: text,
        targetCount: 1,
        type: AzkarItemType.quran,
        surahNumber: surahNumber,
        surahName: surahName,
      );
}

/// One surah with its Quranic duas.
class QuranSurahModel {
  const QuranSurahModel({
    required this.number,
    required this.name,
    required this.duas,
  });

  final int number;
  final String name;
  final List<QuranDuaModel> duas;

  factory QuranSurahModel.fromJson(Map<String, dynamic> json) {
    final rawDuas = json[AzkarQuranKeys.duasField];
    return QuranSurahModel(
      number: (json[AzkarQuranKeys.numberField] as num).toInt(),
      name: json[AzkarQuranKeys.nameField] as String,
      duas: [
        if (rawDuas is List)
          for (final entry in rawDuas)
            if (entry is Map)
              QuranDuaModel.fromJson(entry.cast<String, dynamic>()),
      ],
    );
  }

  AzkarSurah toEntity() => AzkarSurah(number: number, name: name);
}
