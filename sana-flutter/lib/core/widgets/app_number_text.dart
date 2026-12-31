import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_number_formatter.dart';

/// Shared count display (spec Part 1): compact Arabic digits from 1,000 up
/// («١٢٫٣ ألف», «١٫٢ مليون») and the full value below, shrinking instead of
/// overflowing. Screen readers always hear the full un-abbreviated value.
class AppNumberText extends StatelessWidget {
  const AppNumberText(
    this.value, {
    required this.style,
    this.semanticsLabel,
    this.textAlign,
    super.key,
  });

  final int value;

  /// Named style from [AppTextStyles]; required for visible text style.
  final TextStyle style;

  /// Accessibility label override; defaults to the full value digits.
  final String? semanticsLabel;

  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final display = AppNumberFormatter.compactLocalized(context.l10n, value);
    return Semantics(
      label: semanticsLabel ?? AppNumberFormatter.full(value),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          display,
          maxLines: AppConstants.max1,
          textAlign: textAlign,
          style: style,
        ),
      ),
    );
  }
}
