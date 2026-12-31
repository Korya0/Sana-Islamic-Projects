abstract class RemoteErrorReporter {
  Future<void> reportError({
    required String message,
    required Object? error,
    required StackTrace? stackTrace,
    required String level,
  });
}
