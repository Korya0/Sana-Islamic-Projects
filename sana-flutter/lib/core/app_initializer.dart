import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/error/error_reporter.dart';
import 'package:sana/core/l10n/generated/app_localizations.dart';
import 'package:sana/core/utils/logging/app_bloc_observer.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';

abstract final class AppInitializer {
  static ErrorReporter? _reporter;
  static final List<(Object, StackTrace)> _pendingErrors = [];

  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    ErrorWidget.builder = (details) => Builder(
      builder: (context) {
        final l10n = Localizations.of<AppLocalizations>(
          context,
          AppLocalizations,
        );
        return Scaffold(
          body: AppStateContent(
            icon: AppIcons.error,
            iconColor: context.colors.errorText,
            title: l10n?.errorPageNotFound ?? AppConstants.errorGenericFallback,
            message: l10n?.errorGeneric ?? AppConstants.errorGenericFallback,
            buttonLabel: l10n?.stateRetry ?? AppConstants.errorGenericFallback,
            onPressed: () => context.popOrGo(AppRoutes.home),
          ),
        );
      },
    );

    await initDependencies();
    final logger = getIt<AppLogger>();
    final reporter = getIt<ErrorReporter>();
    _reporter = reporter;
    for (final (error, stackTrace) in _pendingErrors) {
      reporter.recordPlatformError(error, stackTrace);
    }
    _pendingErrors.clear();
    FlutterError.onError = (details) {
      reporter.recordFlutterError(details);
      FlutterError.presentError(details);
    };
    PlatformDispatcher.instance.onError = reporter.recordPlatformError;
    Bloc.observer = AppBlocObserver(logger);
  }

  static void handleZoneError(Object error, StackTrace stackTrace) {
    final reporter = _reporter;
    if (reporter == null) {
      _pendingErrors.add((error, stackTrace));
      return;
    }
    reporter.recordPlatformError(error, stackTrace);
  }
}
