import 'package:flutter/material.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';

// Main home scaffold: feature sections composed by the router. The
// tasbeeh card (phase 2) joins above the adhkar section here.
class HomeView extends StatelessWidget {
  const HomeView({required this.adhkarSection, super.key});

  /// Adhkar section composed by the app router (no cross-feature import).
  final Widget adhkarSection;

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
        child: adhkarSection,
      ),
    );
  }
}
