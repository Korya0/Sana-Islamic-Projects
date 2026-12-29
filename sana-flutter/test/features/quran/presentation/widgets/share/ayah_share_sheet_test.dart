import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/l10n/generated/app_localizations_ar.dart';
import 'package:sana/core/widgets/controls/app_button.dart';
import 'package:sana/features/quran/domain/entities/ayah_share_item.dart';
import 'package:sana/features/quran/presentation/widgets/share/ayah_share_sheet.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  final l10n = AppLocalizationsAr();

  const shortItem = [
    AyahShareItem(
      surahNumber: 112,
      surahName: 'الإخلاص',
      ayahNumber: 1,
      ayahUQNumber: 6222,
      text: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
      showBasmalah: true,
    ),
  ];

  final veryLongItem = [
    AyahShareItem(
      surahNumber: 2,
      surahName: 'البقرة',
      ayahNumber: 282,
      ayahUQNumber: 289,
      text: List.filled(180, 'يَا أَيُّهَا الَّذِينَ آمَنُوا').join(' '),
    ),
  ];

  testWidgets('renders short ayah preview and enables share in light mode', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Scaffold(
        body: SingleChildScrollView(
          child: AyahShareSheet(items: shortItem, initialIsDark: false),
        ),
      ),
    );

    expect(find.text(l10n.quranShareThemeLight), findsOneWidget);
    expect(find.text(l10n.quranShareThemeDark), findsOneWidget);
    expect(find.text(l10n.quranShareOverflowWarning), findsNothing);

    final button = tester.widget<AppButton>(find.byType(AppButton));
    expect(button.onPressed, isNotNull);
  });

  testWidgets('allows toggling to dark mode and handles 2.0 text scaling', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Scaffold(
        body: SingleChildScrollView(
          child: AyahShareSheet(items: shortItem, initialIsDark: false),
        ),
      ),
      brightness: Brightness.dark,
      textScaler: const TextScaler.linear(2.0),
    );

    await tester.tap(find.text(l10n.quranShareThemeDark));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('shows warning and disables share when text exceeds frame', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: AyahShareSheet(items: veryLongItem, initialIsDark: false),
        ),
      ),
    );

    expect(find.text(l10n.quranShareOverflowWarning), findsOneWidget);
    final button = tester.widget<AppButton>(find.byType(AppButton));
    expect(button.onPressed, isNull);
  });
}
