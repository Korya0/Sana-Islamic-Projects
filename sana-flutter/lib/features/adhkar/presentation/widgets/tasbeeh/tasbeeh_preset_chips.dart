import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';

/// The three tasbeeh preset chips (each showing its 33 repetitions),
/// shared by the home section and the tasbeeh screen.
class TasbeehPresetChips extends StatelessWidget {
  const TasbeehPresetChips({required this.onPresetSelected, super.key});

  final ValueChanged<String> onPresetSelected;

  @override
  Widget build(BuildContext context) {
    final presets = [
      context.l10n.tasbeehPresetSubhanAllah,
      context.l10n.tasbeehPresetIstighfar,
      context.l10n.tasbeehPresetAlhamdulillah,
    ];
    return Row(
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
              maxLines: AppConstants.max1,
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
