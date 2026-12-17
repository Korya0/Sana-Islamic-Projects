import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';

/// The shared initial tasbeeh card (spec Part 2), used by the home card and
/// the tasbeeh screen when nothing is saved or selected: title, hint, the
/// three preset chips each showing 33 beneath, and the create action.
class TasbeehInitialCard extends StatelessWidget {
  const TasbeehInitialCard({
    required this.onPresetSelected,
    required this.onCreatePressed,
    super.key,
  });

  final ValueChanged<String> onPresetSelected;
  final VoidCallback onCreatePressed;

  @override
  Widget build(BuildContext context) {
    final presets = [
      context.l10n.tasbeehPresetSubhanAllah,
      context.l10n.tasbeehPresetIstighfar,
      context.l10n.tasbeehPresetAlhamdulillah,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.tasbeehTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font14W700Primary(context),
              ),
            ),
            AppPressable(
              onPressed: onCreatePressed,
              child: Text(
                context.l10n.tasbeehCreate,
                style: AppTextStyles.font12W700Brand(context),
              ),
            ),
          ],
        ),
        const AppGap(AppSpacing.s4),
        Text(
          context.l10n.tasbeehChooseZikr,
          style: AppTextStyles.font12W500Secondary(context),
        ),
        const AppGap(AppSpacing.s12),
        Row(
          children: [
            for (var index = 0; index < presets.length; index++) ...[
              if (index > 0) const AppGap.horizontal(AppSpacing.s8),
              Expanded(
                child: _PresetChip(
                  text: presets[index],
                  onTap: () => onPresetSelected(presets[index]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s8,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.r12),
          border: Border.all(
            width: AppSpacing.bw1,
            color: context.colors.dividerColor,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTextStyles.font14W700Primary(context),
            ),
            const AppGap(AppSpacing.s2),
            Text(
              '${AdhkarLimits.tasbeehPresetTarget}',
              style: AppTextStyles.font12W500Secondary(context),
            ),
          ],
        ),
      ),
    );
  }
}
