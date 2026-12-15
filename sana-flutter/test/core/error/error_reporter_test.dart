import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/error_reporter.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

void main() {
  group('ErrorReporter', () {
    late _RecordingLogger logger;
    late ErrorReporter reporter;

    setUp(() {
      logger = _RecordingLogger();
      reporter = ErrorReporter(logger);
    });

    test('recordFlutterError logs the formatted exception and stack', () {
      final exception = StateError('boom');
      final stackTrace = StackTrace.current;
      final details = FlutterErrorDetails(
        exception: exception,
        stack: stackTrace,
      );

      reporter.recordFlutterError(details);

      expect(logger.errors, hasLength(1));
      final recorded = logger.errors.single;
      expect(recorded.message, contains('FlutterError:'));
      expect(recorded.message, contains('boom'));
      expect(recorded.error, same(exception));
      expect(recorded.stackTrace, same(stackTrace));
    });

    test('recordFlutterError formats a plain Exception', () {
      final exception = Exception('plain boom');

      reporter.recordFlutterError(FlutterErrorDetails(exception: exception));

      expect(logger.errors, hasLength(1));
      final recorded = logger.errors.single;
      expect(recorded.message, contains('FlutterError: Exception: plain boom'));
      expect(recorded.error, same(exception));
    });

    test('recordFlutterError handles a non-Error thrown object', () {
      const thrown = 'plain string failure';

      reporter.recordFlutterError(const FlutterErrorDetails(exception: thrown));

      expect(logger.errors, hasLength(1));
      final recorded = logger.errors.single;
      expect(recorded.message, contains('FlutterError: plain string failure'));
      expect(recorded.error, same(thrown));
    });

    test('recordFlutterError forwards a null stack when none is given', () {
      final exception = StateError('no stack');

      reporter.recordFlutterError(FlutterErrorDetails(exception: exception));

      expect(logger.errors, hasLength(1));
      final recorded = logger.errors.single;
      expect(recorded.error, same(exception));
      expect(recorded.stackTrace, isNull);
    });

    test('recordPlatformError logs a string error with an empty stack', () {
      const error = 'platform string failure';

      final handled = reporter.recordPlatformError(error, StackTrace.empty);

      expect(handled, isTrue);
      expect(logger.errors, hasLength(1));
      final recorded = logger.errors.single;
      expect(recorded.message, 'Uncaught error');
      expect(recorded.error, same(error));
      expect(recorded.stackTrace, same(StackTrace.empty));
    });

    test('multiple reports accumulate in call order', () {
      reporter.recordFlutterError(
        FlutterErrorDetails(exception: StateError('first')),
      );
      reporter.recordPlatformError(StateError('second'), StackTrace.empty);

      expect(logger.errors, hasLength(2));
      expect(logger.errors.first.message, contains('FlutterError:'));
      expect(logger.errors.last.message, 'Uncaught error');
    });

    test('recordPlatformError logs the error and reports handled', () {
      final error = StateError('platform boom');
      final stackTrace = StackTrace.current;

      final handled = reporter.recordPlatformError(error, stackTrace);

      expect(handled, isTrue);
      expect(logger.errors, hasLength(1));
      final recorded = logger.errors.single;
      expect(recorded.message, 'Uncaught error');
      expect(recorded.error, same(error));
      expect(recorded.stackTrace, same(stackTrace));
    });
  });
}

class _RecordedError {
  const _RecordedError(this.message, this.error, this.stackTrace);

  final String message;
  final Object? error;
  final StackTrace? stackTrace;
}

class _RecordingLogger extends AppLogger {
  final List<_RecordedError> errors = [];

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    errors.add(_RecordedError(message, error, stackTrace));
  }
}
