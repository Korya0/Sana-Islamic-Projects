import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/router/features/qibla_router.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/names_of_allah_home_section.dart';
import 'package:sana/features/quran/presentation/widgets/quran_reading_section.dart';

/// Home page sections composed from each feature's home section widget.
Widget buildHomeSections(BuildContext context) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    const QuranReadingSection(),
    const Spacer(),
    Row(
      children: [
        Expanded(child: buildQiblaHomeSection(context)),
        const AppGap.horizontal(AppSpacing.s12),
        Expanded(child: const NamesOfAllahHomeSection()),
      ],
    ),
  ],
);
