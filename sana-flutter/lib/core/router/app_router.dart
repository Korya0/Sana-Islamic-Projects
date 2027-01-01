import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/router/features/adhkar_router.dart';
import 'package:sana/core/router/features/names_of_allah_router.dart';
import 'package:sana/core/router/features/qibla_router.dart';
import 'package:sana/core/router/features/quran_router.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/nav_bar/main_view.dart';
import 'package:sana/features/settings/presentation/views/settings_view.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/home/presentation/widgets/home_sections.dart';
import 'package:sana/features/home/presentation/views/home_view.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/views/adhkar_home_view.dart';

final GoRouter appRouter = createAppRouter();

GoRouter createAppRouter() {
  final router = GoRouter(
    // intialLocation
    initialLocation: AppRoutes.home,

    // errorPageBuilde
    errorBuilder: (context, state) => Scaffold(
      body: AppStateContent(
        icon: AppIcons.error,
        iconColor: context.colors.errorText,
        title: context.l10n.errorPageNotFound,
        message: context.l10n.errorGeneric,
      ),
    ),

    // routes
    routes: [
      // features routes
      ...adhkarRouteList(),
      ...qiblaRouteList(),
      ...namesOfAllahRouteList(),
      ...quranRouteList(),

      // main routes
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainView(navigationShell: navigationShell),
        branches: [
          // home route
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: AppRoutes.homeName,
                path: AppRoutes.home,
                builder: (context, state) =>
                    HomeView(sections: buildHomeSections(context)),
              ),
            ],
          ),

          // adhkar route
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: AppRoutes.adhkarHomeName,
                path: AppRoutes.adhkarHome,
                builder: (context, state) => MultiBlocProvider(
                  providers: [
                    BlocProvider<CategoriesCubit>(
                      create: (_) => getIt<CategoriesCubit>()..load(),
                    ),
                    BlocProvider<ReadingSettingsCubit>(
                      create: (_) => getIt<ReadingSettingsCubit>()..load(),
                    ),
                    BlocProvider<TasbeehCubit>(
                      create: (_) => getIt<TasbeehCubit>()..load(),
                    ),
                  ],
                  child: const AdhkarHomeView(),
                ),
              ),
            ],
          ),

          // settings route
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: AppRoutes.settingsName,
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsView(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  return router;
}
