import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_logger.dart';

// Logs cubit/bloc errors and state transitions.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver(this._logger);

  final AppLogger _logger;

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    // Local-only: avoid noisy remote reporting for non-actionable/expected
    // bloc errors. Uncaught errors are reported by the global ErrorReporter.
    _logger.error(
      '${bloc.runtimeType} error',
      error: error,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    // High-frequency updates of the same state type (sensor readings) are
    // skipped so the console only shows real transitions.
    if (change.currentState.runtimeType != change.nextState.runtimeType) {
      _logger.debug(
        '${bloc.runtimeType} ${change.currentState} -> ${change.nextState}',
      );
    }
    super.onChange(bloc, change);
  }
}
