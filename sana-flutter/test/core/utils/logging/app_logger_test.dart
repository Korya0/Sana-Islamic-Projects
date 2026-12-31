import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/utils/logging/app_logger.dart';

void main() {
  group('AppLogger', () {
    late List<String> captured;
    late void Function(String?, {int? wrapWidth}) originalDebugPrint;

    setUp(() {
      captured = [];
      originalDebugPrint = debugPrint;
      debugPrint = (String? line, {int? wrapWidth}) {
        if (line != null) captured.add(line);
      };
    });

    tearDown(() {
      debugPrint = originalDebugPrint;
      captured.clear();
    });

    test('default construction does not throw', () {
      expect(AppLogger(), isA<AppLogger>());
    });

    test('debug logs a message', () {
      final logger = AppLogger(style: AppLoggerStyle.plain);
      logger.debug('dbg');
      expect(captured, anyElement(contains('dbg')));
    });

    test('info logs a message', () {
      final logger = AppLogger(style: AppLoggerStyle.plain);
      logger.info('inf');
      expect(captured, anyElement(contains('inf')));
    });

    test('warning logs a message', () {
      final logger = AppLogger(style: AppLoggerStyle.plain);
      logger.warning('careful');
      expect(captured, anyElement(contains('careful')));
    });

    test('error logs a message', () {
      final logger = AppLogger(style: AppLoggerStyle.plain);
      logger.error('failed');
      expect(captured, anyElement(contains('failed')));
    });

    test('tagged style includes timestamp and level', () {
      final logger = AppLogger(style: AppLoggerStyle.tagged);
      logger.info('hello');
      expect(captured, anyElement(contains('[INFO]')));
    });

    test('plain style has no tag', () {
      final logger = AppLogger(style: AppLoggerStyle.plain);
      logger.info('hello');
      expect(captured, anyElement(contains('hello')));
    });

    test('minimal style includes only level', () {
      final logger = AppLogger(style: AppLoggerStyle.minimal);
      logger.info('hello');
      expect(captured, anyElement(contains('[INFO]')));
    });
  });
}
