import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/error_reporter.dart';
import 'package:sana/core/error/remote_error_reporter.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

void main() {
  group('ErrorReporter', () {
    test('recordFlutterError forwards to remote reporter', () {
      final remote = _FakeRemoteErrorReporter();
      final reporter = ErrorReporter(AppLogger(), remote);

      reporter.recordFlutterError(
        FlutterErrorDetails(
          exception: StateError('boom'),
          stack: StackTrace.current,
          library: 'test-lib',
          context: ErrorDescription('building widget'),
        ),
      );

      expect(remote.calls, 1);
      expect(remote.lastMessage, contains('FlutterError'));
      expect(remote.lastLevel, 'fatal');
      expect(remote.lastContext?['source'], 'flutter');
      expect(remote.lastContext?['library'], 'test-lib');
    });

    test('recordPlatformError returns true and forwards to remote reporter', () {
      final remote = _FakeRemoteErrorReporter();
      final reporter = ErrorReporter(AppLogger(), remote);

      final handled = reporter.recordPlatformError(
        StateError('platform'),
        StackTrace.current,
      );

      expect(handled, isTrue);
      expect(remote.calls, 1);
      expect(remote.lastMessage, 'Uncaught error');
      expect(remote.lastLevel, 'fatal');
      expect(remote.lastContext?['source'], 'platform');
    });

    test('recordHandledError forwards handled context', () {
      final remote = _FakeRemoteErrorReporter();
      final reporter = ErrorReporter(AppLogger(), remote);

      reporter.recordHandledError(
        'Repository: load failed',
        error: StateError('x'),
        stackTrace: StackTrace.current,
        context: const <String, Object?>{'feature': 'qibla'},
      );

      expect(remote.calls, 1);
      expect(remote.lastLevel, 'error');
      expect(remote.lastContext?['handled'], isTrue);
      expect(remote.lastContext?['source'], 'handled');
      expect(remote.lastContext?['feature'], 'qibla');
    });

    test('remote reporter failure is swallowed', () async {
      final remote = _ThrowingRemoteErrorReporter();
      final reporter = ErrorReporter(AppLogger(), remote);

      reporter.recordPlatformError(StateError('platform'), StackTrace.current);
      await Future<void>.delayed(Duration.zero);

      expect(remote.calls, 1);
    });
  });
}

class _FakeRemoteErrorReporter extends RemoteErrorReporter {
  int calls = 0;
  String? lastMessage;
  Object? lastError;
  StackTrace? lastStackTrace;
  String? lastLevel;
  Map<String, Object?>? lastContext;

  @override
  Future<void> reportError({
    required String message,
    required Object? error,
    required StackTrace? stackTrace,
    String level = 'error',
    Map<String, Object?>? context,
  }) async {
    calls++;
    lastMessage = message;
    lastError = error;
    lastStackTrace = stackTrace;
    lastLevel = level;
    lastContext = context;
  }
}

class _ThrowingRemoteErrorReporter extends RemoteErrorReporter {
  int calls = 0;

  @override
  Future<void> reportError({
    required String message,
    required Object? error,
    required StackTrace? stackTrace,
    String level = 'error',
    Map<String, Object?>? context,
  }) async {
    calls++;
    throw StateError('remote failed');
  }
}
