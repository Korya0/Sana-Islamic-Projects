import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart' hide GoRouterHelper;

import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/names_of_allah/presentation/views/names_of_allah_view.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/names_of_allah_home_section.dart';

Widget buildNamesOfAllahHomeSection(BuildContext context) =>
    const NamesOfAllahHomeSection();

List<RouteBase> namesOfAllahRouteList() => [
  GoRoute(
    name: AppRoutes.namesOfAllahName,
    path: AppRoutes.namesOfAllah,
    builder: (context, state) => BlocProvider<NamesOfAllahCubit>(
      create: (BuildContext context) {
        final cubit = getIt<NamesOfAllahCubit>();
        unawaited(cubit.load());
        return cubit;
      },
      child: const NamesOfAllahView(),
    ),
  ),
];
