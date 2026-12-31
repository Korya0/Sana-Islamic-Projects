import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/editor/category_editor_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/views/adhkar_reader_view.dart';
import 'package:sana/features/adhkar/presentation/views/category_editor_view.dart';
import 'package:sana/features/adhkar/presentation/views/tasbeeh_view.dart';

abstract final class AdhkarRoutes {
  static const String readerName = 'adhkarReader';
  static const String readerPath = '/reader/:categoryKey';
  static const String tasbeehName = 'tasbeeh';
  static const String tasbeehPath = '/tasbeeh';
  static const String editorName = 'adhkarEditor';
  static const String editorPath = '/editor/:categoryKey';
  static const String newCategorySegment = 'new';
  static const String categoryKey = 'categoryKey';
}

List<RouteBase> adhkarRouteList() => [
  GoRoute(
    name: AdhkarRoutes.readerName,
    path: AdhkarRoutes.readerPath,
    builder: (context, state) {
      final segment =
          state.pathParameters[AdhkarRoutes.categoryKey] ?? AppConstants.empty;
      if (segment.isEmpty) {
        return const SizedBox.shrink();
      }
      return MultiBlocProvider(
        providers: [
          BlocProvider<ReaderCubit>(
            create: (_) => getIt<ReaderCubit>()..load(segment),
          ),
          BlocProvider<CategoriesCubit>(
            create: (_) => getIt<CategoriesCubit>()..load(),
          ),
        ],
        child: AdhkarReaderView(categoryKey: segment),
      );
    },
  ),
  GoRoute(
    name: AdhkarRoutes.editorName,
    path: AdhkarRoutes.editorPath,
    builder: (context, state) {
      final segment = state.pathParameters['categoryKey'];
      final categoryKey = segment == AdhkarRoutes.newCategorySegment
          ? null
          : segment;
      return BlocProvider<CategoryEditorCubit>(
        create: (_) =>
            getIt<CategoryEditorCubit>()..load(categoryKey: categoryKey),
        child: const CategoryEditorView(),
      );
    },
  ),
  GoRoute(
    name: AdhkarRoutes.tasbeehName,
    path: AdhkarRoutes.tasbeehPath,
    builder: (context, state) => BlocProvider<TasbeehReminderCubit>(
      create: (_) => getIt<TasbeehReminderCubit>(),
      child: BlocProvider<TasbeehCubit>(
        create: (_) => getIt<TasbeehCubit>()..load(),
        child: const TasbeehView(),
      ),
    ),
  ),
];
