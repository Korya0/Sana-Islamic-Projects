import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';

// Placeholder home. The TEMP widget showcase that used to live here was
// removed 2026-12-16; the real home composition lands with integration.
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
        child: Text(
          context.l10n.appTitle,
          style: AppTextStyles.font16W700Brand(context),
        ),
      ),
    );
  }
}
