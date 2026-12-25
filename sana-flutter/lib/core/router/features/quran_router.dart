import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/router/app_routes.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';
import 'package:sana/features/quran/presentation/views/quran_view.dart';
import 'package:sana/features/quran/presentation/widgets/quran_reading_section.dart';

/// Quran routes registered into `app_router.dart`.
List<RouteBase> quranRouteList() => [
  GoRoute(
    name: AppRoutes.quranName,
    path: AppRoutes.quran,
    builder: (context, state) {
      final extra = state.extra;
      return QuranView(
        initialShortcut: extra is QuranLibraryShortcut ? extra : null,
      );
    },
  ),
];

/// Quran quick-action strip composed into the top of `HomeView`.
Widget buildQuranHomeSection(BuildContext context) =>
    const QuranReadingSection();
