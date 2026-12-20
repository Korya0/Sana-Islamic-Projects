import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_text_button.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_bordered_container.dart';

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
      alignment: WrapAlignment.center,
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
    return AppTextButton(
      label: text,
      onPressed: onTap,
      textStyle: AppTextStyles.font14W700Primary(context),
      color: context.colors.primary,
      // The border hugs the text + underline; the 48 tap floor stays outside.
      decorator: (content) => AdhkarBorderedContainer(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s4,
        ),
        borderRadius: AppRadius.r12,
        child: content,
      ),
    );
  }
}
