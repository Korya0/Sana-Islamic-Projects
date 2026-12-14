import 'package:flutter/material.dart';

import 'package:sana/core/extensions/context_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';

// Placeholder home.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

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
        child: Center(
          child: Text(
            context.l10n.appTitle,
            style: AppTextStyles.font16W700Brand(context),
          ),
        ),
      ),
    );
  }
}
