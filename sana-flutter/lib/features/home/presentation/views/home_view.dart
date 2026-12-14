import 'package:flutter/material.dart';

import 'package:sana/core/extensions/context_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_back_button.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';

// Temporary showcase: adopted state pattern only.
const _errorDemoFraction = 0.55;
const _emptyDemoFraction = 0.45;

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final errorHeight = context.screenHeight * _errorDemoFraction;
    final emptyHeight = context.screenHeight * _emptyDemoFraction;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.appTitle,
          style: AppTextStyles.font20W700Primary(context),
        ),
        leading: AppBackButton(tooltip: l10n.backButtonTooltip),
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s16,
          context.topPadding + AppSpacing.s16,
          AppSpacing.s16,
          context.screenBottom,
        ),
        children: [
          AppSectionHeader(title: l10n.statesSection),
          const AppGap(AppSpacing.s8),
          SizedBox(
            height: errorHeight,
            child: AppStateView(
              icon: AppIcons.error,
              iconColor: context.colors.errorText,
              title: l10n.stateErrorTitle,
              message: l10n.errorMessage,
              buttonLabel: l10n.stateRetry,
              onPressed: () {},
              fillHeight: errorHeight,
            ),
          ),
          const AppGap(AppSpacing.s16),
          SizedBox(
            height: emptyHeight,
            child: AppStateView(
              icon: AppIcons.empty,
              iconColor: context.colors.iconSecondary,
              title: l10n.emptyTitle,
              message: l10n.emptyMessage,
              fillHeight: emptyHeight,
            ),
          ),
          const AppGap(AppSpacing.s16),
          AppStateView(
            icon: AppIcons.info,
            title: l10n.stateErrorTitle,
            steps: [l10n.stateStep1, l10n.stateStep2, l10n.stateStep3],
            variant: AppStateVariant.inline,
          ),
        ],
      ),
    );
  }
}
