import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/l10n/generated/app_localizations.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';
import 'package:sana/features/quran/presentation/widgets/quran_reading_section.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'QuranReadingSection renders actions and navigates (${brightness.name})',
      (tester) async {
        QuranLibraryShortcut? pushedShortcut;
        var pushedCount = 0;

        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const Scaffold(
                body: Padding(
                  padding: EdgeInsets.all(AppSpacing.s16),
                  child: QuranReadingSection(),
                ),
              ),
            ),
            GoRoute(
              path: AppRoutes.quran,
              builder: (_, state) {
                pushedCount++;
                pushedShortcut = state.extra as QuranLibraryShortcut?;
                return const Scaffold(body: Text('reader'));
              },
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router,
            theme: brightness == Brightness.dark
                ? AppTheme.dark()
                : AppTheme.light(),
            locale: const Locale('ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        );
        await tester.pump();

        final context = tester.element(find.byType(QuranReadingSection));
        final l10n = AppLocalizations.of(context);

        expect(find.text(l10n.quranReadingTitle), findsOneWidget);
        expect(find.text(l10n.quranStartReading), findsAtLeastNWidgets(1));
        expect(find.text(l10n.quranIndex), findsAtLeastNWidgets(1));
        expect(find.text(l10n.quranBookmarks), findsAtLeastNWidgets(1));

        await tester.tap(find.text(l10n.quranIndex).first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(pushedCount, 1);
        expect(pushedShortcut, QuranLibraryShortcut.tab);

        router.pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.text(l10n.quranBookmarks).first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(pushedCount, 2);
        expect(pushedShortcut, QuranLibraryShortcut.quranBookmarks);
      },
    );
  }
}
