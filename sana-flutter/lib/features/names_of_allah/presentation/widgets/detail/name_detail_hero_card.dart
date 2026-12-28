import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_prev_next_bar.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';

class NameDetailHeroCard extends StatelessWidget {
  const NameDetailHeroCard({
    required this.item,
    this.onPrevious,
    this.onNext,
    this.previousLabel,
    this.nextLabel,
    super.key,
  });

  final NameOfAllahModel item;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final String? previousLabel;
  final String? nextLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPrevNextBar(
            center: Text(
              item.nameArabic,
              textAlign: TextAlign.center,
              style: AppTextStyles.font24W700Brand(context),
            ),
            onPrevious: onPrevious,
            onNext: onNext,
            previousLabel: previousLabel,
            nextLabel: nextLabel,
            previousKey: const ValueKey('names_previous'),
            nextKey: const ValueKey('names_next'),
          ),
          const AppGap(AppSpacing.s12),
          const AppDivider(),
          const AppGap(AppSpacing.s12),
          Text(
            l10n.namesOfAllahMeaningLabel,
            style: AppTextStyles.font12W500Secondary(context),
          ),
          const AppGap(AppSpacing.s4),
          Text(item.meaning, style: AppTextStyles.font16W700Primary(context)),
        ],
      ),
    );
  }
}
