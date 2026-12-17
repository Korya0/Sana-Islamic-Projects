import 'package:sana/core/utils/text/arabic_text.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';

/// Form rules for custom azkar categories and items (spec Parts 3 and 5),
/// on top of the shared [ArabicText] primitives.
abstract final class CustomAzkarValidators {
  /// True when the normalized name has at least three Arabic letters, fits
  /// the category name cap, and duplicates no existing name.
  static bool validName(
    String name, {
    Iterable<String> existingNames = const [],
  }) =>
      ArabicText.hasLetters(name) &&
      ArabicText.normalize(name).length <= AdhkarLimits.customCategoryNameMax &&
      !ArabicText.isDuplicate(name, existingNames);

  /// True when the zikr text has enough Arabic letters, fits the text cap,
  /// and duplicates no sibling item.
  static bool validZikrText(
    String text, {
    Iterable<String> siblingTexts = const [],
  }) =>
      ArabicText.hasLetters(text) &&
      ArabicText.normalize(text).length <= AdhkarLimits.tasbeehTextMax &&
      !ArabicText.isDuplicate(text, siblingTexts);
}
