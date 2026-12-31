import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:sana/core/error/remote_error_reporter.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

// Single funnel for uncaught and manually reported errors. Logs locally via
// [AppLogger] and, when a [RemoteErrorReporter] is provided, forwards errors to
// a remote service (e.g. crash/observability SDK) without blocking the caller.
class ErrorReporter {
  const ErrorReporter(this._logger, [this._remote]);

  final AppLogger _logger;
  final RemoteErrorReporter? _remote;

  void recordFlutterError(FlutterErrorDetails details) {
    final context = details.context;
    _logger.error(
      'FlutterError: ${details.exceptionAsString()}',
      error: details.exception,
      stackTrace: details.stack,
    );
    _sendRemote(
      message: 'FlutterError: ${details.exceptionAsString()}',
      error: details.exception,
      stackTrace: details.stack,
      level: 'fatal',
      context: <String, Object?>{
        'source': 'flutter',
        if (details.library != null) 'library': details.library,
        if (context != null) 'context': context.toDescription(),
      },
    );
  }

  bool recordPlatformError(Object error, StackTrace stackTrace) {
    _logger.error('Uncaught error', error: error, stackTrace: stackTrace);
    _sendRemote(
      message: 'Uncaught error',
      error: error,
      stackTrace: stackTrace,
      level: 'fatal',
      context: const <String, Object?>{'source': 'platform'},
    );
    return true;
  }

  /// Reports a handled/non-fatal error that was already handled by app logic
  /// (for example converted to a Failure) but is still useful to observe.
  void recordHandledError(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? context,
  }) {
    _logger.error(message, error: error, stackTrace: stackTrace);
    _sendRemote(
      message: message,
      error: error,
      stackTrace: stackTrace,
      level: 'error',
      context: <String, Object?>{
        'handled': true,
        'source': 'handled',
        ...?context,
      },
    );
  }

  void recordWarning(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? context,
  }) {
    _logger.warning(message, error: error, stackTrace: stackTrace);
    _sendRemote(
      message: message,
      error: error,
      stackTrace: stackTrace,
      level: 'warning',
      context: <String, Object?>{
        'handled': true,
        'source': 'warning',
        ...?context,
      },
    );
  }

  Future<void> close() async {
    final remote = _remote;
    if (remote == null) return;
    try {
      await remote.close();
    } on Object catch (error, stackTrace) {
      _logger.warning(
        'ErrorReporter: remote close failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _sendRemote({
    required String message,
    required Object? error,
    required StackTrace? stackTrace,
    required String level,
    Map<String, Object?>? context,
  }) {
    final remote = _remote;
    if (remote == null) return;
    unawaited(
      _safeSendRemote(remote, message, error, stackTrace, level, context),
    );
  }

  Future<void> _safeSendRemote(
    RemoteErrorReporter remote,
    String message,
    Object? error,
    StackTrace? stackTrace,
    String level,
    Map<String, Object?>? context,
  ) async {
    try {
      await remote.reportError(
        message: message,
        error: error,
        stackTrace: stackTrace,
        level: level,
        context: context,
      );
    } on Object catch (sendError, sendStackTrace) {
      _logger.warning(
        'ErrorReporter: remote report failed',
        error: sendError,
        stackTrace: sendStackTrace,
      );
    }
  }
}
