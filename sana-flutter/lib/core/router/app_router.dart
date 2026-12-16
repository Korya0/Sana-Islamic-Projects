import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_section.dart';
import 'package:sana/features/home/presentation/views/home_view.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const homeName = 'home';
}

final GoRouter appRouter = createAppRouter();

GoRouter createAppRouter() => GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(
      name: AppRoutes.homeName,
      path: AppRoutes.home,
      builder: (context, state) => BlocProvider<CategoriesCubit>(
        // TEMP callbacks: reader navigation (task 10), the add-category
        // flow (custom-azkar phase), and the options sheet (task 11) are
        // wired by their own tasks; the section already renders/loads.
        create: (_) => getIt<CategoriesCubit>()..load(),
        child: HomeView(
          adhkarSection: AdhkarHomeSection(
            onCategoryTap: (_) {},
            onAddCategoryTap: () {},
            onOptionsPressed: () {},
          ),
        ),
      ),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: AppStateContent(
      icon: AppIcons.error,
      iconColor: context.colors.errorText,
      title: context.l10n.errorPageNotFound,
      message: context.l10n.errorGeneric,
    ),
  ),
);
