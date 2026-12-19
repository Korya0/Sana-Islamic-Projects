import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

/// The three name-only tasbeeh preset chips, shared by the home section and
/// the tasbeeh screen. The salawat comes first (spec Part 4). Chips size to
/// their text and wrap to the next line instead of being squeezed equally.
class TasbeehPresetChips extends StatelessWidget {
  const TasbeehPresetChips({required this.onPresetSelected, super.key});

  final ValueChanged<String> onPresetSelected;

  @override
  Widget build(BuildContext context) {
    final presets = [
      context.l10n.tasbeehPresetSalatAlaNabi,
      context.l10n.tasbeehPresetIstighfar,
      context.l10n.tasbeehPresetAlhamdulillah,
    ];
    return Wrap(
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s8,
      children: [
        for (final preset in presets)
          _PresetChip(text: preset, onTap: () => onPresetSelected(preset)),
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
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTextStyles.font14W700Primary(context),
        ),
      ),
    );
  }
}
