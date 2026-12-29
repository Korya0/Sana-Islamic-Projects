import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_text_button.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_bordered_container.dart';

/// The three name-only tasbeeh preset choices, shared by the home section and
/// the tasbeeh screen, followed by an optional create action. The salawat
/// comes first (spec Part 4).
class TasbeehPresetChips extends StatelessWidget {
  const TasbeehPresetChips({
    required this.onPresetSelected,
    this.onCreatePressed,
    super.key,
  });

  final ValueChanged<String> onPresetSelected;
  final VoidCallback? onCreatePressed;

  @override
  Widget build(BuildContext context) {
    final presets = [
      context.l10n.tasbeehPresetSalatAlaNabi,
      context.l10n.tasbeehPresetIstighfar,
      context.l10n.tasbeehPresetAlhamdulillah,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            for (final preset in presets)
              _PresetChip(text: preset, onTap: () => onPresetSelected(preset)),
          ],
        ),
        if (onCreatePressed != null) ...[
          const AppGap(AppSpacing.s12),
          Center(
            child: AppTextButton(
              buttonKey: const ValueKey('tasbeeh_create_button'),
              label: context.l10n.tasbeehCreate,
              leadingIcon: AppIcons.add,
              onPressed: onCreatePressed,
              textStyle: AppTextStyles.font14W700Primary(context),
              color: context.colors.primary,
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
    return AppTextButton(
      label: text,
      onPressed: onTap,
      showUnderline: false,
      textStyle: AppTextStyles.font14W700Primary(context),
      color: context.colors.primary,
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
