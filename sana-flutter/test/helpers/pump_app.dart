import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/l10n/generated/app_localizations.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/controls/app_scroll_behavior.dart';

// Pumps a widget under the app theme, RTL Arabic locale, and text clamp.
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('ar'),
  bool settle = true,
  TextScaler? textScaler,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: brightness == Brightness.dark ? AppTheme.dark() : AppTheme.light(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      scrollBehavior: const AppScrollBehavior(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: context.withClampedTextScale(child ?? const SizedBox.shrink()),
      ),
      home: child,
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }
}

// Pumps a router-driven app under the same theme, locale, and text clamp.
Future<void> pumpRouterApp(
  WidgetTester tester,
  RouterConfig<Object> routerConfig, {
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('ar'),
  TextScaler? textScaler,
}) async {
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: routerConfig,
      theme: brightness == Brightness.dark ? AppTheme.dark() : AppTheme.light(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      scrollBehavior: const AppScrollBehavior(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: context.withClampedTextScale(child ?? const SizedBox.shrink()),
      ),
    ),
  );
}
