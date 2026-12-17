import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/validators/tasbeeh_validators.dart';

/// Form rules for custom azkar categories and items (spec Parts 3 and 5),
/// reusing the tasbeeh text primitives.
abstract final class CustomAzkarValidators {
  /// True when the normalized name has at least three Arabic letters, fits
  /// the category name cap, and duplicates no existing name.
  static bool validName(
    String name, {
    Iterable<String> existingNames = const [],
  }) =>
      TasbeehValidators.hasEnoughLetters(name) &&
      TasbeehValidators.normalizeText(name).length <=
          AdhkarLimits.customCategoryNameMax &&
      !TasbeehValidators.isDuplicate(name, existingNames);

  /// True when the zikr text passes every tasbeeh text rule against its
  /// sibling items.
  static bool validZikrText(
    String text, {
    Iterable<String> siblingTexts = const [],
  }) => TasbeehValidators.isValidText(text, existing: siblingTexts);
}
