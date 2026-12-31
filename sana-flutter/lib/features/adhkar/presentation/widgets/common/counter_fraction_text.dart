import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_number_formatter.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';

/// Unified counter display: `current / target` with distinct colors.
/// When [targetCount] is null, renders `current / ∞` (free counting).
class CounterFractionText extends StatelessWidget {
  const CounterFractionText({
    required this.currentCount,
    required this.targetCount,
    required this.currentStyle,
    required this.secondaryStyle,
    this.textAlign,
    super.key,
  });

  final int currentCount;

  /// Repetitions target, or null for free counting (shows infinity).
  final int? targetCount;
  final TextStyle currentStyle;
  final TextStyle secondaryStyle;
  final TextAlign? textAlign;

  static const String _separator = AdhkarLimits.counterSeparator;
  static const String _infinity = AdhkarLimits.counterInfinity;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = AppNumberFormatter.compactLocalized(l10n, currentCount);
    final target = targetCount == null
        ? _infinity
        : AppNumberFormatter.compactLocalized(l10n, targetCount!);
    final fullCurrent = AppNumberFormatter.full(currentCount);
    final semanticsLabel = targetCount == null
        ? fullCurrent
        : '$fullCurrent$_separator${AppNumberFormatter.full(targetCount!)}';
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: current, style: currentStyle),
            TextSpan(text: _separator, style: secondaryStyle),
            TextSpan(text: target, style: secondaryStyle),
          ],
        ),
        maxLines: AppConstants.max1,
        textAlign: textAlign,
      ),
    );
  }
}
