import 'package:flutter/foundation.dart';

enum AppLoggerStyle {
  plain,
  tagged,
  minimal,
}

class AppLogger {
  static const String _reset = '\x1B[0m';
  static const String _debugColor = '\x1B[36m';
  static const String _infoColor = '\x1B[32m';
  static const String _warnColor = '\x1B[33m';
  static const String _errorColor = '\x1B[31m';

  final AppLoggerStyle _style;
  final bool _isDebug;

  AppLogger({this._style = AppLoggerStyle.tagged})
      : _isDebug = bool.fromEnvironment('dart.vm.product') == false;

  String _color(String level) => switch (level) {
        'DEBUG' => _debugColor,
        'INFO' => _infoColor,
        'WARN' => _warnColor,
        'ERROR' => _errorColor,
        _ => '',
      };

  void _log(String level, String message,
      {Object? error, StackTrace? stackTrace}) {
    if (!_isDebug && level != 'ERROR' && level != 'WARN') return;

    final timestamp = DateTime.now().toString().substring(11, 19);
    final color = _color(level);
    final tag = switch (_style) {
      AppLoggerStyle.plain => '',
      AppLoggerStyle.tagged =>
          '$color[$timestamp] [$level]$_reset ',
      AppLoggerStyle.minimal => '$color[$level]$_reset ',
    };

    final buffer = StringBuffer();
    buffer.write('\n\n');
    buffer.write(tag);
    buffer.write(message);

    if (error != null) {
      buffer.write('\n  Error: $error');
    }
    if (stackTrace != null) {
      buffer.write('\n  Stack: $stackTrace');
    }

    debugPrint(buffer.toString());
  }

  void debug(String message) => _log('DEBUG', message);

  void info(String message) => _log('INFO', message);

  void warning(String message, {Object? error, StackTrace? stackTrace}) =>
      _log('WARN', message, error: error, stackTrace: stackTrace);

  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      _log('ERROR', message, error: error, stackTrace: stackTrace);
}
