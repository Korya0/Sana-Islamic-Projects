import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';

/// Shared shell for a titled detail section: the section header sits above
/// the card containing the section body.
class NameDetailSectionCard extends StatelessWidget {
  const NameDetailSectionCard({
    required this.title,
    required this.child,
    super.key,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: title),
        const AppGap(AppSpacing.s8),
        AppCard(child: child),
      ],
    );
  }
}
