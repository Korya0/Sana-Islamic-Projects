import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart' hide GoRouterHelper;

import 'package:sana/core/di/service_locator.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/names_of_allah/presentation/views/names_of_allah_view.dart';

abstract final class NamesOfAllahRoutes {
  static const namesOfAllah = '/names-of-allah';
  static const namesOfAllahName = 'namesOfAllah';
}

List<RouteBase> namesOfAllahRouteList() => [
  GoRoute(
    name: NamesOfAllahRoutes.namesOfAllahName,
    path: NamesOfAllahRoutes.namesOfAllah,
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
