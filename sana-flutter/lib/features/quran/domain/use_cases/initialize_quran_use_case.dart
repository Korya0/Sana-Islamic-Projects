import 'package:quran_library/quran_library.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

class InitializeQuranUseCase {
  InitializeQuranUseCase({required this.logger, Future<void> Function()? init})
    : _init = init ?? QuranLibrary.init;

  final Future<void> Function() _init;
  final AppLogger logger;
  bool _isInitialized = false;
  Future<Result<void>>? _inFlight;

  bool get isInitialized => _isInitialized;

  // Initialize once per flight; concurrent callers share the pending future.
  Future<Result<void>> call() => _inFlight ??= _run();

  Future<Result<void>> _run() async {
    try {
      await _init();
      _isInitialized = true;
      return const Success<void>(null);
    } on Object catch (error, stackTrace) {
      logger.error(
        'InitializeQuranUseCase: initialization failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult<void>(QuranInitFailure());
    } finally {
      _inFlight = null;
    }
  }
}
