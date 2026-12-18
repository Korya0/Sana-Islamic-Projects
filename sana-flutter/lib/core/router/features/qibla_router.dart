import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart' hide GoRouterHelper;
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_cubit.dart';
import 'package:sana/features/qibla/presentation/views/qibla_view.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_home_section.dart';

abstract final class QiblaRoutes {
  static const qibla = '/qibla';
  static const qiblaName = 'qibla';
}

Widget buildQiblaHomeSection(BuildContext context) => QiblaHomeSection(
  onTap: () => unawaited(context.pushNamed(QiblaRoutes.qiblaName)),
);

List<RouteBase> qiblaRouteList() => [
  GoRoute(
    name: QiblaRoutes.qiblaName,
    path: QiblaRoutes.qibla,
    builder: (context, state) => BlocProvider<QiblaCubit>(
      create: (_) {
        final cubit = getIt<QiblaCubit>();
        unawaited(cubit.initialize());
        return cubit;
      },
      child: const QiblaView(),
    ),
  ),
];
