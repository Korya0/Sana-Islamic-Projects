import 'package:flutter/material.dart';
import 'package:sana/core/router/features/names_of_allah_router.dart';
import 'package:sana/core/router/features/qibla_router.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/quran/presentation/widgets/quran_reading_section.dart';

/// Home page sections composed from each feature's home section widget.
Widget buildHomeSections(BuildContext context) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    const QuranReadingSection(),
    const AppGap(AppSpacing.s24),
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        buildQiblaHomeSection(context),
        const AppGap(AppSpacing.s12),
        buildNamesOfAllahHomeSection(context),
      ],
    ),
  ],
);
