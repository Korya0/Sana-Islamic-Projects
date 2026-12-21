import 'package:logger/logger.dart';

// Release-redacted. Never log secrets/PII.
class AppLogger {
  // Pretty-printer layout: stack frames shown, and wrapping width.
  static const int _methodCount = 2;
  static const int _errorMethodCount = 8;
  static const int _lineLength = 120;

  AppLogger([Logger? logger])
    : _logger =
          logger ??
          Logger(
            filter: DevelopmentFilter(),
            printer: PrettyPrinter(
              methodCount: _methodCount,
              errorMethodCount: _errorMethodCount,
              lineLength: _lineLength,
              colors: true,
              printEmojis: true,
              dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
            ),
          );

  final Logger _logger;

  void debug(String message) => _logger.d(message);

  void info(String message) => _logger.i(message);

  void warning(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  void error(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }
}
