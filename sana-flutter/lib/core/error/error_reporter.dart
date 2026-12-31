import 'package:flutter/foundation.dart';

import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/core/error/remote_error_reporter.dart';

// Single funnel for uncaught errors. Logs locally via [AppLogger] and, when a
// [RemoteErrorReporter] is provided, forwards errors to a remote service
// (e.g. Sentry, LogRocket) without blocking the caller.
class ErrorReporter {
  const ErrorReporter(this._logger, [this._remote]);

  final AppLogger _logger;
  final RemoteErrorReporter? _remote;

  void recordFlutterError(FlutterErrorDetails details) {
    _logger.error(
      'FlutterError: ${details.exceptionAsString()}',
      error: details.exception,
      stackTrace: details.stack,
    );
    _sendRemote(
      'FlutterError: ${details.exceptionAsString()}',
      details.exception,
      details.stack,
      'ERROR',
    );
  }

  bool recordPlatformError(Object error, StackTrace stackTrace) {
    _logger.error('Uncaught error', error: error, stackTrace: stackTrace);
    _sendRemote('Uncaught error', error, stackTrace, 'ERROR');
    return true;
  }

  Future<void> _sendRemote(
    String message,
    Object? error,
    StackTrace? stackTrace,
    String level,
  ) async {
    final remote = _remote;
    if (remote != null) {
      await remote.reportError(
        message: message,
        error: error,
        stackTrace: stackTrace,
        level: level,
      );
    }
  }
}
