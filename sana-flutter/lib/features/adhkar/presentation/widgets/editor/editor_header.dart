import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_header.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

/// Header shared by the full-screen editors (category editor, zikr form):
/// back button, centered title, and the text Save action at the end.
class EditorHeader extends StatelessWidget {
  const EditorHeader({
    required this.title,
    required this.canSave,
    required this.onBackPressed,
    required this.onSavePressed,
    this.saveButtonKey,
    super.key,
  });

  final String title;
  final bool canSave;
  final VoidCallback onBackPressed;
  final VoidCallback onSavePressed;
  final Key? saveButtonKey;

  @override
  Widget build(BuildContext context) {
    return AppTopBar(
      title: title,
      backTooltip: context.l10n.adhkarBack,
      onBackPressed: onBackPressed,
      trailing: AppPressable(
        key: saveButtonKey,
        onPressed: canSave ? onSavePressed : null,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.s8,
            vertical: AppSpacing.s12,
          ),
          child: Text(
            context.l10n.save,
            style: AppTextStyles.font14W700Primary(context).copyWith(
              color: canSave
                  ? context.colors.textBrand
                  : context.colors.textDisabled,
            ),
          ),
        ),
      ),
    );
  }
}
