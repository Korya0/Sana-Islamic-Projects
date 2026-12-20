import 'package:flutter/material.dart';

import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_number_formatter.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/validators/tasbeeh_validators.dart';

/// Shared live validation for the dhikr text/target fields of the zikr form
/// and the tasbeeh form sheet: same rules, same messages, one copy.

/// Whether both fields pass: valid text (letters, cap, no duplicate) and a
/// valid optional target.
bool isValidDhikrForm({
  required String text,
  required String targetText,
  Iterable<String> existingTexts = const [],
}) =>
    TasbeehValidators.isValidText(text, existing: existingTexts) &&
    TasbeehValidators.isValidTarget(int.tryParse(targetText));

/// Live message under the text field; null while empty or valid.
String? dhikrTextError(
  BuildContext context,
  String text,
  Iterable<String> existingTexts,
) {
  if (text.isEmpty) return null;
  if (!TasbeehValidators.hasEnoughLetters(text)) {
    return context.l10n.textTooShort;
  }
  if (TasbeehValidators.isDuplicate(text, existingTexts)) {
    return context.l10n.textDuplicate;
  }
  return null;
}

/// Live message under the target field; null while empty or valid.
String? dhikrTargetError(BuildContext context, String targetText) {
  if (targetText.isEmpty) return null;
  if (!TasbeehValidators.isValidTarget(int.tryParse(targetText))) {
    return context.l10n.targetInvalid(
      AppNumberFormatter.grouped(AdhkarLimits.countCap),
    );
  }
  return null;
}
