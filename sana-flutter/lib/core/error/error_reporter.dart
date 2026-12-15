import 'package:flutter/foundation.dart';

import 'package:sana/core/utils/logging/app_logger.dart';

// Single funnel for uncaught errors.
class ErrorReporter {
  const ErrorReporter(this._logger);

  final AppLogger _logger;

  void recordFlutterError(FlutterErrorDetails details) {
    _logger.error(
      'FlutterError: ${details.exceptionAsString()}',
      error: details.exception,
      stackTrace: details.stack,
    );
  }

  bool recordPlatformError(Object error, StackTrace stackTrace) {
    _logger.error('Uncaught error', error: error, stackTrace: stackTrace);
    return true;
  }
}
