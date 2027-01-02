import 'package:flutter/foundation.dart';

import 'package:sana/features/names_of_allah/data/constants/names_of_allah_keys.dart';

String _readString(Map<String, dynamic> json, String key) =>
    (json[key] as String? ?? '').trim();

int? _readInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}

/// A Quranic verse or Hadith evidence entry attached to a Name of Allah.
@immutable
final class NameEvidenceModel {
  const NameEvidenceModel({
    required this.text,
    required this.source,
    this.surahNumber,
    this.ayahStart,
    this.ayahEnd,
  });

  factory NameEvidenceModel.fromJson(Map<String, dynamic> json) {
    return NameEvidenceModel(
      text: _readString(json, NamesOfAllahKeys.text),
      source: _readString(json, NamesOfAllahKeys.source),
      surahNumber: _readInt(json, NamesOfAllahKeys.surahNumber),
      ayahStart: _readInt(json, NamesOfAllahKeys.ayahStart),
      ayahEnd: _readInt(json, NamesOfAllahKeys.ayahEnd),
    );
  }

  final String text;
  final String source;

  /// Surah number for Quranic evidence (1-114) when structurally identified.
  final int? surahNumber;

  /// First ayah number for Quranic evidence when structurally identified.
  final int? ayahStart;

  /// Last ayah number for Quranic evidence when structurally identified.
  final int? ayahEnd;

  /// Whether this evidence has enough structured data to render the unified
  /// Mushaf Quranic pattern (banner + hafs ayah + ayah-end marker).
  bool get hasStructuredQuranReference =>
      surahNumber != null && ayahStart != null && ayahEnd != null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NameEvidenceModel &&
          text == other.text &&
          source == other.source &&
          surahNumber == other.surahNumber &&
          ayahStart == other.ayahStart &&
          ayahEnd == other.ayahEnd;

  @override
  int get hashCode =>
      Object.hash(text, source, surahNumber, ayahStart, ayahEnd);
}

/// One of the 99 Names of Allah loaded from the bundled JSON dataset.
@immutable
final class NameOfAllahModel {
  const NameOfAllahModel({
    required this.id,
    required this.name,
    required this.nameArabic,
    required this.meaning,
    required this.explanation,
    required this.quranEvidence,
    required this.hadithEvidence,
    required this.scholarlyStatements,
    required this.relatedNames,
  });

  factory NameOfAllahModel.fromJson(Map<String, dynamic> json) {
    final id = _readInt(json, NamesOfAllahKeys.id);
    if (id == null) {
      throw const FormatException(
        'Missing or invalid integer "${NamesOfAllahKeys.id}"',
      );
    }
    return NameOfAllahModel(
      id: id,
      name: _readString(json, NamesOfAllahKeys.name),
      nameArabic: _readString(json, NamesOfAllahKeys.nameArabic),
      meaning: _readString(json, NamesOfAllahKeys.meaning),
      explanation: _readString(json, NamesOfAllahKeys.explanation),
      quranEvidence: _parseEvidenceList(json[NamesOfAllahKeys.quranEvidence]),
      hadithEvidence: _parseEvidenceList(json[NamesOfAllahKeys.hadithEvidence]),
      scholarlyStatements: _parseStringList(
        json[NamesOfAllahKeys.scholarlyStatements],
      ),
      relatedNames: _parseStringList(json[NamesOfAllahKeys.relatedNames]),
    );
  }

  final int id;
  final String name;
  final String nameArabic;
  final String meaning;
  final String explanation;
  final List<NameEvidenceModel> quranEvidence;
  final List<NameEvidenceModel> hadithEvidence;
  final List<String> scholarlyStatements;
  final List<String> relatedNames;

  static List<NameEvidenceModel> _parseEvidenceList(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is Map<String, dynamic>) NameEvidenceModel.fromJson(entry),
    ];
  }

  static List<String> _parseStringList(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is String && entry.trim().isNotEmpty) entry.trim(),
    ];
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NameOfAllahModel &&
          id == other.id &&
          name == other.name &&
          nameArabic == other.nameArabic &&
          meaning == other.meaning &&
          explanation == other.explanation &&
          listEquals(quranEvidence, other.quranEvidence) &&
          listEquals(hadithEvidence, other.hadithEvidence) &&
          listEquals(scholarlyStatements, other.scholarlyStatements) &&
          listEquals(relatedNames, other.relatedNames);

  @override
  int get hashCode => Object.hash(
    id,
    name,
    nameArabic,
    meaning,
    explanation,
    Object.hashAll(quranEvidence),
    Object.hashAll(hadithEvidence),
    Object.hashAll(scholarlyStatements),
    Object.hashAll(relatedNames),
  );
}
