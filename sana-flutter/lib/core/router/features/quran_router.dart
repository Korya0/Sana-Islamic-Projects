import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/services/app_settings/app_settings_service.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';
import 'package:sana/features/quran/presentation/views/quran_view.dart';

/// Quran routes registered into `app_router.dart`.
List<RouteBase> quranRouteList() => [
  GoRoute(
    name: AppRoutes.quranName,
    path: AppRoutes.quran,
    builder: (context, state) {
      final extra = state.extra;
      return BlocProvider<QuranCubit>(
        create: (_) {
          final cubit = getIt<QuranCubit>();
          unawaited(cubit.initialize());
          return cubit;
        },
        child: QuranView(
          microphonePermissionService: getIt<MicrophonePermissionService>(),
          appSettingsService: getIt<AppSettingsService>(),
          initialShortcut: extra is QuranLibraryShortcut ? extra : null,
        ),
      );
    },
  ),
];
