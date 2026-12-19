import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart' hide GoRouterHelper;

import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/names_of_allah/presentation/views/names_of_allah_detail_view.dart';
import 'package:sana/features/names_of_allah/presentation/views/names_of_allah_view.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/names_of_allah_home_section.dart';

abstract final class NamesOfAllahRoutes {
  static const namesOfAllah = '/names-of-allah';
  static const namesOfAllahName = 'namesOfAllah';
  static const idParam = 'id';
  static const namesOfAllahDetail = '/names-of-allah/:$idParam';
  static const namesOfAllahDetailName = 'namesOfAllahDetail';
}

Widget buildNamesOfAllahHomeSection(BuildContext context) =>
    NamesOfAllahHomeSection(
      onTap: () =>
          unawaited(context.pushNamed(NamesOfAllahRoutes.namesOfAllahName)),
    );

List<RouteBase> namesOfAllahRouteList() => [
  GoRoute(
    name: NamesOfAllahRoutes.namesOfAllahName,
    path: NamesOfAllahRoutes.namesOfAllah,
    builder: (context, state) => BlocProvider<NamesOfAllahCubit>(
      create: (_) {
        final cubit = getIt<NamesOfAllahCubit>();
        unawaited(cubit.load());
        return cubit;
      },
      child: const NamesOfAllahView(),
    ),
  ),
  GoRoute(
    name: NamesOfAllahRoutes.namesOfAllahDetailName,
    path: NamesOfAllahRoutes.namesOfAllahDetail,
    builder: (context, state) {
      final rawId = state.pathParameters[NamesOfAllahRoutes.idParam];
      final initialId = int.tryParse(rawId ?? '');
      return BlocProvider<NamesOfAllahCubit>(
        create: (_) {
          final cubit = getIt<NamesOfAllahCubit>();
          unawaited(cubit.load());
          return cubit;
        },
        child: NamesOfAllahDetailView(
          initialId: initialId,
          onIdChanged: (id) => unawaited(
            context.replaceNamed(
              NamesOfAllahRoutes.namesOfAllahDetailName,
              pathParameters: {NamesOfAllahRoutes.idParam: '$id'},
            ),
          ),
        ),
      );
    },
  ),
];
