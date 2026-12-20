import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';

/// One focused zikr card in the reader (spec Part 1): the centered text that
/// scrolls inside the card, with the virtue section under a divider.
class AdhkarReaderCard extends StatelessWidget {
  const AdhkarReaderCard({
    required this.text,
    required this.fontSize,
    this.virtue,
    super.key,
  });

  final String text;
  final double fontSize;
  final String? virtue;

  @override
  Widget build(BuildContext context) {
    final trimmedVirtue = virtue?.trim();
    return AppCard(
      // No outer padding: the scroll viewport must reach the card border so
      // long text clips there, not 12 px before it. The inset moves inside
      // the scroll as content padding.
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight > AppSpacing.s24
                  ? constraints.maxHeight - AppSpacing.s24
                  : 0,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
          ),
        ),
      ),
    );
  }
}
