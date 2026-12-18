import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';

class NameDetailTextSection extends StatelessWidget {
  const NameDetailTextSection({
    required this.title,
    required this.body,
    super.key,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(title: title),
          const AppGap(AppSpacing.s8),
          Text(body, style: AppTextStyles.font14W500Primary(context)),
        ],
      ),
    );
  }
}

class NameDetailEvidenceSection extends StatelessWidget {
  const NameDetailEvidenceSection({
    required this.title,
    required this.evidences,
    required this.isQuran,
    super.key,
  });

  final String title;
  final List<NameEvidenceModel> evidences;
  final bool isQuran;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(title: title),
          const AppGap(AppSpacing.s8),
          for (var i = 0; i < evidences.length; i++) ...[
            if (i > 0) ...[
              const AppGap(AppSpacing.s12),
              const AppDivider(),
              const AppGap(AppSpacing.s12),
            ],
            Text(
              evidences[i].text,
              style: isQuran
                  ? AppTextStyles.fontQuran24W400Primary(context)
                  : AppTextStyles.font14W500Primary(context),
            ),
            if (evidences[i].source.isNotEmpty) ...[
              const AppGap(AppSpacing.s4),
              Text(
                evidences[i].source,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class NameDetailScholarlySection extends StatelessWidget {
  const NameDetailScholarlySection({
    required this.title,
    required this.statements,
    super.key,
  });

  final String title;
  final List<String> statements;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(title: title),
          const AppGap(AppSpacing.s8),
          for (var i = 0; i < statements.length; i++) ...[
            if (i > 0) ...[
              const AppGap(AppSpacing.s12),
              const AppDivider(),
              const AppGap(AppSpacing.s12),
            ],
            Text(
              statements[i],
              style: AppTextStyles.font14W500Primary(context),
            ),
          ],
        ],
      ),
    );
  }
}
