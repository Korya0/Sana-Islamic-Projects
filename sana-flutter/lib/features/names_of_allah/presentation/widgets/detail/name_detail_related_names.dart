import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_section_card.dart';

/// Related names as display-only chips in the details sheet: they name
/// the kinship but never navigate away from the shown name.
class NameDetailRelatedNames extends StatelessWidget {
  const NameDetailRelatedNames({
    required this.title,
    required this.targets,
    super.key,
  });

  final String title;
  final List<NameOfAllahModel> targets;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return NameDetailSectionCard(
      title: title,
      child: Wrap(
        spacing: AppSpacing.s8,
        runSpacing: AppSpacing.s8,
        children: [
          for (final target in targets)
            DecoratedBox(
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
        ],
      ),
    );
  }
}
