import 'package:go_router/go_router.dart';

import 'package:sana/core/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_state_views.dart';
import 'package:sana/features/home/presentation/views/home_view.dart';

abstract final class AppRoutes {
  static const home = '/';
}

GoRouter createAppRouter() => GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const HomeView(),
    ),
  ],
  errorBuilder: (context, state) =>
      AppErrorView(message: context.l10n.errorPageNotFound),
);
