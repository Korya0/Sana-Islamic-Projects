import 'package:sana/core/utils/helpers/arabic_text.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';

/// Form rules for custom azkar categories and items (spec Parts 3 and 5),
/// on top of the shared [ArabicText] primitives.
abstract final class CustomAzkarValidators {
  /// True when the normalized name has at least three Arabic letters, fits
  /// the category name cap, and duplicates no existing name.
  static bool validName(
    String name, {
    Iterable<String> existingNames = const [],
  }) => ArabicText.isValidField(
    name,
    maxLength: AdhkarLimits.customCategoryNameMax,
    existing: existingNames,
  );

  /// True when the zikr text has enough Arabic letters, fits the text cap,
  /// and duplicates no sibling item.
  static bool validZikrText(
    String text, {
    Iterable<String> siblingTexts = const [],
  }) => ArabicText.isValidField(
    text,
    maxLength: AdhkarLimits.tasbeehTextMax,
    existing: siblingTexts,
  );
}
