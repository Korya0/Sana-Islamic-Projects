import 'package:sana/core/utils/helpers/arabic_text.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';

/// Resolves related-name labels to unique names in the loaded dataset.
abstract final class NameDetailRelatedResolver {
  static List<NameOfAllahModel> resolve(
    List<NameOfAllahModel> allNames,
    List<String> relatedNames,
  ) {
    final seenIds = <int>{};
    final resolved = <NameOfAllahModel>[];
    for (final relatedName in relatedNames) {
      final match = _findByName(allNames, relatedName);
      if (match != null && seenIds.add(match.id)) {
        resolved.add(match);
      }
    }
    return resolved;
  }

  static NameOfAllahModel? _findByName(
    List<NameOfAllahModel> allNames,
    String targetName,
  ) {
    for (final candidate in allNames) {
      if (candidate.name == targetName || candidate.nameArabic == targetName) {
        return candidate;
      }
    }

    final canonicalTarget = ArabicText.normalizeForNameMatching(targetName);
    if (canonicalTarget.isEmpty) return null;

    NameOfAllahModel? match;
    for (final candidate in allNames) {
      if (ArabicText.normalizeForNameMatching(candidate.name) ==
              canonicalTarget ||
          ArabicText.normalizeForNameMatching(candidate.nameArabic) ==
              canonicalTarget) {
        if (match != null && match.id != candidate.id) return null;
        match = candidate;
      }
    }
    return match;
  }
}
