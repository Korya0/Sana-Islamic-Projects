import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/cubit/theme/theme_cubit.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s16,
          context.topPadding + AppSpacing.s16,
          AppSpacing.s16,
          context.screenBottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [const _ThemeModeTile()],
        ),
      ),
    );
  }
}

class _ThemeModeTile extends StatelessWidget {
  const _ThemeModeTile();

  Future<void> _openThemeModeSheet(BuildContext context) async {
    await AppBottomSheet.show<void>(
      context,
      title: context.l10n.themeModeTitle,
      body: const _ThemeModeOptions(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onPressed: () => _openThemeModeSheet(context),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.s16),
        child: Text(
          context.l10n.themeModeTitle,
          maxLines: AppConstants.max1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.start,
          style: AppTextStyles.font16W700Primary(context),
        ),
      ),
    );
  }
}

class _ThemeModeOptions extends StatelessWidget {
  const _ThemeModeOptions();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _OptionRow(
              mode: ThemeMode.light,
              label: context.l10n.themeModeLight,
              selected: mode == ThemeMode.light,
            ),
            _OptionRow(
              mode: ThemeMode.dark,
              label: context.l10n.themeModeDark,
              selected: mode == ThemeMode.dark,
            ),
            _OptionRow(
              mode: ThemeMode.system,
              label: context.l10n.themeModeSystem,
              selected: mode == ThemeMode.system,
            ),
          ],
        );
      },
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.mode,
    required this.label,
    required this.selected,
  });

  final ThemeMode mode;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onPressed: () {
        context.read<ThemeCubit>().setMode(mode);
        context.popRoot();
      },
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.s12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: AppConstants.max1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.start,
                style: AppTextStyles.font14W500Primary(context),
              ),
            ),
            if (selected)
              Icon(
                AppIcons.check,
                size: AppSpacing.icon20,
                color: context.colors.iconBrand,
              ),
          ],
        ),
      ),
    );
  }
}
