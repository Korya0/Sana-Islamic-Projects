import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';

// Main home scaffold: feature sections composed by the router.
class HomeView extends StatelessWidget {
  const HomeView({required this.sections, super.key});

  /// Composed feature sections (the home never imports a feature).
  final Widget sections;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s16,
          context.topPadding + AppSpacing.s16,
          AppSpacing.s16,
          context.screenBottom,
        ),
        child: sections,
      ),
    );
  }
}
