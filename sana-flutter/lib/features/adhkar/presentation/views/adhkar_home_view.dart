import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/adhkar/presentation/adhkar_navigation.dart';

/// Adhkar & Tasbeeh home tab: fixed Tasbeeh section above a single unified
/// internally-scrolling Adhkar grid card. The outer view does not scroll.
class AdhkarHomeView extends StatelessWidget {
  const AdhkarHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          context.screenPaddingX,
          context.topPadding + AppSpacing.s16,
          context.screenPaddingX,
          context.screenBottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            buildTasbeehHomeSection(context),
            const AppGap(AppSpacing.s16),
            Expanded(child: buildAdhkarHomeSection(context)),
          ],
        ),
      ),
    );
  }
}
