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

  String _formatCompact(BuildContext context, int value) {
    final compact = AppNumberFormatter.compact(value);
    final l10n = context.l10n;
    final unit = switch (compact.unit) {
      CompactNumberUnit.none => '',
      CompactNumberUnit.thousand => l10n.appNumberThousand,
      CompactNumberUnit.million => l10n.appNumberMillion,
      CompactNumberUnit.billion => l10n.appNumberBillion,
    };
    if (unit.isEmpty) return compact.digits;
    return '${compact.digits} $unit';
  }

  @override
  Widget build(BuildContext context) {
    final current = _formatCompact(context, currentCount);
    final target = targetCount == null
        ? _infinity
        : _formatCompact(context, targetCount!);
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
