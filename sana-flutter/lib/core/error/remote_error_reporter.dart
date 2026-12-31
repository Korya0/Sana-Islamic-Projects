/// Contract for forwarding app errors to a remote crash/observability service.
///
/// Implementations should be resilient and avoid throwing to callers.
abstract class RemoteErrorReporter {
  Future<void> reportError({
    required String message,
    required Object? error,
    required StackTrace? stackTrace,
    String level = 'error',
    Map<String, Object?>? context,
  });

  /// Optional hook for SDKs that need graceful shutdown/flush.
  Future<void> close() async {}
}
