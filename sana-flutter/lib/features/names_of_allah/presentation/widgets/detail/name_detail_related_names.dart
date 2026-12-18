import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';

class NameDetailRelatedNames extends StatelessWidget {
  const NameDetailRelatedNames({
    required this.title,
    required this.targets,
    required this.onTap,
    super.key,
  });

  final String title;
  final List<NameOfAllahModel> targets;
  final ValueChanged<NameOfAllahModel> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(title: title),
          const AppGap(AppSpacing.s8),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              for (final target in targets)
                AppPressable(
                  onPressed: () => onTap(target),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceSelected,
                      borderRadius: BorderRadius.circular(AppRadius.r12),
                      border: Border.all(color: colors.borderBrand),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s12,
                        vertical: AppSpacing.s8,
                      ),
                      child: Text(
                        target.nameArabic,
                        style: AppTextStyles.font14W700Brand(context),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
