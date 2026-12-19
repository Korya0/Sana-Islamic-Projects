import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

extension AppNavigationContextX on BuildContext {
  bool get canPop => GoRouter.of(this).canPop();

  void go(String location) => GoRouter.of(this).go(location);

  Future<T?> push<T>(String location, {Object? extra}) =>
      GoRouter.of(this).push<T>(location, extra: extra);

  void pop<T>([T? result]) => GoRouter.of(this).pop(result);

  void replace(String location) => GoRouter.of(this).replace(location);

  void popOrGo(String location) {
    if (canPop) {
      pop();
    } else {
      go(location);
    }
  }

  /// Pops when possible, otherwise lands on the home route (a screen opened
  /// directly from a notification has nothing beneath it).
  void popOrHome() => popOrGo('/');

  void goNamed(
    String name, {
    Object? extra,
    Map<String, String> pathParameters = const {},
    Map<String, dynamic> queryParameters = const {},
  }) => GoRouter.of(this).goNamed(
    name,
    extra: extra,
    pathParameters: pathParameters,
    queryParameters: queryParameters,
  );

  Future<T?> pushNamed<T>(
    String name, {
    Object? extra,
    Map<String, String> pathParameters = const {},
    Map<String, dynamic> queryParameters = const {},
  }) => GoRouter.of(this).pushNamed<T>(
    name,
    extra: extra,
    pathParameters: pathParameters,
    queryParameters: queryParameters,
  );

  Future<T?> replaceNamed<T>(
    String name, {
    Object? extra,
    Map<String, String> pathParameters = const {},
    Map<String, dynamic> queryParameters = const {},
  }) => GoRouter.of(this).replaceNamed<T>(
    name,
    extra: extra,
    pathParameters: pathParameters,
    queryParameters: queryParameters,
  );
}
