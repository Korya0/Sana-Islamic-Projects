import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/router/app_routes.dart';

extension AppNavigationContextX on BuildContext {
  bool get canPop => GoRouter.maybeOf(this)?.canPop() ?? Navigator.of(this).canPop();

  Future<T?> push<T>(String location, {Object? extra}) =>
      GoRouter.of(this).push<T>(location, extra: extra);

  void pop<T>([T? result]) => GoRouter.of(this).pop(result);

  /// Pops the nearest root-navigator route (dialogs/sheets opened with
  /// `useRootNavigator: true`), not the go_router page stack.
  void popRoot<T>([T? result]) =>
      Navigator.of(this, rootNavigator: true).pop(result);

  void popOrGo(String location) {
    if (canPop) {
      pop();
    } else {
      GoRouter.of(this).go(location);
    }
  }

  /// Pops when possible, otherwise lands on the home route (a screen opened
  /// directly from a notification has nothing beneath it).
  void popOrHome() => popOrGo(AppRoutes.home);

  Future<T?> pushNamed<T>(
    String name, {
    Map<String, String> pathParameters = const {},
    Map<String, dynamic> queryParameters = const {},
  }) => GoRouter.of(this).pushNamed<T>(
    name,
    pathParameters: pathParameters,
    queryParameters: queryParameters,
  );

  Future<T?> replaceNamed<T>(
    String name, {
    Map<String, String> pathParameters = const {},
    Map<String, dynamic> queryParameters = const {},
  }) => GoRouter.of(this).replaceNamed<T>(
    name,
    pathParameters: pathParameters,
    queryParameters: queryParameters,
  );
}
