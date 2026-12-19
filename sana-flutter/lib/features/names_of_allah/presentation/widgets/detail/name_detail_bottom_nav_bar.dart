import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_button.dart';

class NameDetailBottomNavBar extends StatelessWidget {
  const NameDetailBottomNavBar({
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(
            color: context.colors.dividerColor,
            width: AppSpacing.bw1,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s16,
          AppSpacing.s12,
          AppSpacing.s16,
          context.screenBottom,
        ),
        child: Row(
          children: [
            Expanded(
              child: AppButton(
                label: l10n.namesOfAllahPrevious,
                variant: AppButtonVariant.outline,
                isExpanded: true,
                onPressed: onPrevious,
              ),
            ),
            const AppGap.horizontal(AppSpacing.s12),
            Expanded(
              child: AppButton(
                label: l10n.namesOfAllahNext,
                variant: AppButtonVariant.primary,
                isExpanded: true,
                onPressed: onNext,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
