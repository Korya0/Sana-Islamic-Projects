import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/cubit/theme/theme_cubit.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/l10n/generated/app_localizations.dart';
import 'package:sana/core/router/app_router.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/widgets/controls/app_scroll_behavior.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ThemeCubit>(
      create: (_) => getIt<ThemeCubit>(),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, mode) => MaterialApp.router(
          onGenerateTitle: (context) => context.l10n.appTitle,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: mode,
          routerConfig: appRouter,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          scrollBehavior: const AppScrollBehavior(),
          builder: (context, child) {
            final barIcons = context.brightness == Brightness.dark
                ? Brightness.light
                : Brightness.dark;
            return context.withClampedTextScale(
              AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: AppColorsCommon.transparent,
                  systemNavigationBarColor: AppColorsCommon.transparent,
                  systemNavigationBarDividerColor: AppColorsCommon.transparent,
                  statusBarIconBrightness: barIcons,
                  systemNavigationBarIconBrightness: barIcons,
                  systemNavigationBarContrastEnforced: false,
                  systemStatusBarContrastEnforced: false,
                ),
                child: context.tapToUnfocus(child ?? const SizedBox.shrink()),
              ),
            );
          },
        ),
      ),
    );
  }
}
