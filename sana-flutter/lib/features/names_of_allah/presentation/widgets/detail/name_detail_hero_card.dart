import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';

class NameDetailHeroCard extends StatelessWidget {
  const NameDetailHeroCard({required this.item, super.key});

  final NameOfAllahModel item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('${item.id}', style: AppTextStyles.font14W700Brand(context)),
              const AppGap.horizontal(AppSpacing.s12),
              Expanded(
                child: Text(
                  item.nameArabic,
                  style: AppTextStyles.font24W700Brand(context),
                ),
              ),
            ],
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
