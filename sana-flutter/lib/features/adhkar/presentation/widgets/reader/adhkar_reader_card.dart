import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';

/// One focused zikr card in the reader (spec Part 1): the centered text that
/// scrolls inside the card, with the virtue section under a divider. The
/// copy and audio actions live in the reading bar below.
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
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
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
