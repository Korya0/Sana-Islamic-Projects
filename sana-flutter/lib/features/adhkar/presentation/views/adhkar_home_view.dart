import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/features/adhkar/presentation/adhkar_navigation.dart';

class AdhkarHomeView extends StatelessWidget {
  const AdhkarHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s16,
          context.topPadding + AppSpacing.s16,
          AppSpacing.s16,
          context.screenBottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            buildTasbeehHomeSection(context),
            const AppGap(AppSpacing.s16),
            buildAdhkarHomeSection(context),
          ],
        ),
      ),
    );
  }
}
