import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';

import 'package:sana/core/utils/logging/app_logger.dart';

void main() {
  group('AppLogger', () {
    late _CapturingOutput output;
    late AppLogger logger;

    setUp(() {
      output = _CapturingOutput();
      logger = AppLogger(
        Logger(
          filter: _PassFilter(),
          printer: _SimplePrinter(),
          output: output,
        ),
      );
    });

    test('debug routes to the debug level', () {
      logger.debug('dbg');

      expect(output.lines, ['debug: dbg | error=null | stack=null']);
    });

    test('info routes to the info level', () {
      logger.info('inf');

      expect(output.lines, ['info: inf | error=null | stack=null']);
    });

    test('warning without error forwards a null error and stack', () {
      logger.warning('careful');

      expect(output.lines, ['warning: careful | error=null | stack=null']);
    });

    test('warning forwards the error and stack trace', () {
      final error = StateError('broken');
      final stackTrace = StackTrace.current;

      logger.warning('careful', error: error, stackTrace: stackTrace);

      expect(output.lines, hasLength(1));
      expect(output.lines.single, contains('warning: careful'));
      expect(output.lines.single, contains('error=Bad state: broken'));
      expect(output.lines.single, contains(stackTrace.toString()));
    });

    test('error forwards the error and stack trace', () {
      final error = StateError('broken');
      final stackTrace = StackTrace.current;

      logger.error('failed', error: error, stackTrace: stackTrace);

      expect(output.lines, hasLength(1));
      expect(output.lines.single, contains('error: failed'));
      expect(output.lines.single, contains('error=Bad state: broken'));
      expect(output.lines.single, contains(stackTrace.toString()));
    });

    test('error without error forwards a null error', () {
      logger.error('failed');

      expect(output.lines, ['error: failed | error=null | stack=null']);
    });

    test('works end to end with the PrettyPrinter', () {
      final prettyOutput = _CapturingOutput();
      final prettyLogger = AppLogger(
        Logger(
          filter: _PassFilter(),
          printer: PrettyPrinter(
            colors: false,
            printEmojis: false,
            methodCount: 0,
            dateTimeFormat: DateTimeFormat.none,
          ),
          output: prettyOutput,
        ),
      );

      prettyLogger.error(
        'pretty failed',
        error: StateError('pretty broken'),
        stackTrace: StackTrace.current,
      );

      final joined = prettyOutput.lines.join('\n');
      expect(joined, contains('pretty failed'));
      expect(joined, contains('pretty broken'));
    });

    test('default construction does not throw', () {
      expect(AppLogger(), isA<AppLogger>());
    });
  });
}

class _PassFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) => true;
}

class _SimplePrinter extends LogPrinter {
  @override
  List<String> log(LogEvent event) {
    return [
      '${event.level.name}: ${event.message} | '
          'error=${event.error} | stack=${event.stackTrace}',
    ];
  }
}

class _CapturingOutput extends LogOutput {
  final List<String> lines = [];

  @override
  void output(OutputEvent event) {
    lines.addAll(event.lines);
  }
}
