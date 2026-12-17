import 'package:flutter/services.dart';

import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/validators/tasbeeh_validators.dart';

/// Input filters for the tasbeeh form fields, built from the domain rules
/// so any future form reuses the same ones. Input formatters are Flutter
/// types, so they live in presentation next to the pure validators.
abstract final class TasbeehFormFormatters {
  /// Arabic letters, diacritics, and spaces only, up to the text cap.
  static final List<TextInputFormatter> text = [
    FilteringTextInputFormatter.allow(TasbeehValidators.allowedTextPattern),
    LengthLimitingTextInputFormatter(AdhkarLimits.tasbeehTextMax),
  ];

  /// English digits only, as many as the count cap allows.
  static final List<TextInputFormatter> target = [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(TasbeehValidators.targetMaxDigits),
  ];
}
