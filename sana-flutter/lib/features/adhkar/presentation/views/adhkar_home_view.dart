import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';

class AdhkarHomeView extends StatelessWidget {
  const AdhkarHomeView({required this.sections, super.key});

  final Widget sections;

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
        child: sections,
      ),
    );
  }
}
