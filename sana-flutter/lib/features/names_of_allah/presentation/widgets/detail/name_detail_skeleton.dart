import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';

/// Shimmer layout shown while a name detail is loading: real section titles
/// over bone placeholders, so nothing reads as actual content.
class NameDetailSkeleton extends StatelessWidget {
  const NameDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SkeletonBone(height: AppSpacing.s24),
              const AppGap(AppSpacing.s12),
              const AppDivider(),
              const AppGap(AppSpacing.s12),
              const _SkeletonBone(height: AppSpacing.s12),
              const AppGap(AppSpacing.s4),
              const _SkeletonBone(height: AppSpacing.s16),
            ],
          ),
        ),
        const AppGap(AppSpacing.s12),
        _TextSectionSkeleton(title: l10n.namesOfAllahExplanationLabel),
        const AppGap(AppSpacing.s12),
        _TextSectionSkeleton(title: l10n.namesOfAllahQuranEvidenceLabel),
      ],
    );
  }
}

class _TextSectionSkeleton extends StatelessWidget {
  const _TextSectionSkeleton({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(title: title),
          const AppGap(AppSpacing.s8),
          const _SkeletonBone(height: AppSpacing.s16),
          const AppGap(AppSpacing.s8),
          const _SkeletonBone(height: AppSpacing.s16),
        ],
      ),
    );
  }
}

class _SkeletonBone extends StatelessWidget {
  const _SkeletonBone({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: context.colors.textDisabled,
        borderRadius: BorderRadius.circular(AppRadius.r8),
      ),
    );
  }
}
