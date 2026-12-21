import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

/// One zikr card in the reading list (spec Part 1): the centered text, the
/// virtue section under a divider, and an optional [footer] holding the item's
/// counter and actions. It grows with its content; the list owns the scroll.
class AdhkarReaderCard extends StatelessWidget {
  const AdhkarReaderCard({
    required this.text,
    required this.fontSize,
    this.virtue,
    this.footer,
    this.onTap,
    super.key,
  });

  final String text;
  final double fontSize;
  final String? virtue;

  /// Counter and actions shown under the content's divider.
  final Widget? footer;

  /// Counts one repetition when the content (not the footer) is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final trimmedVirtue = virtue?.trim();
    final footer = this.footer;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPressable(
            onPressed: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.fontReadingW700Primary(
                    context,
                    fontSize,
                  ),
                ),
                if (trimmedVirtue != null && trimmedVirtue.isNotEmpty) ...[
                  const AppGap(AppSpacing.s24),
                  const AppDivider(),
                  const AppGap(AppSpacing.s12),
                  Text(
                    context.l10n.adhkarVirtue,
                    textAlign: TextAlign.start,
                    style: AppTextStyles.font14W700Brand(context),
                  ),
                  const AppGap(AppSpacing.s4),
                  Text(
                    trimmedVirtue,
                    textAlign: TextAlign.start,
                    style: AppTextStyles.font14W500Secondary(context),
                  ),
                ],
              ],
            ),
          ),
          if (footer != null) ...[
            const AppGap(AppSpacing.s12),
            const AppDivider(),
            const AppGap(AppSpacing.s8),
            footer,
          ],
        ],
      ),
    );
  }
}
