import 'package:flutter/services.dart';

import 'package:sana/core/utils/helpers/arabic_text.dart';

/// Reusable input filters for common field rules, so every feature builds
/// its fields from the same ones. Input formatters are Flutter types, which
/// is why they live here in core next to the pure text rules.
abstract final class AppInputFormatters {
  /// Arabic letters, diacritics, and spaces only, optionally capped.
  static List<TextInputFormatter> arabicText({int? maxLength}) => [
    FilteringTextInputFormatter.allow(ArabicText.allowedPattern),
    if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
  ];

  /// English digits only, optionally capped.
  static List<TextInputFormatter> digits({int? maxLength}) => [
    FilteringTextInputFormatter.digitsOnly,
    if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
  ];
}
