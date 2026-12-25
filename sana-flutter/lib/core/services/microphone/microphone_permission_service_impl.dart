import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/services/microphone/microphone_platform.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

class MicrophonePermissionServiceImpl implements MicrophonePermissionService {
  const MicrophonePermissionServiceImpl({
    required this.logger,
    required this.platform,
  });

  final AppLogger logger;
  final MicrophonePlatform platform;

  @override
  Future<Result<MicrophonePermissionStatus>> checkPermission() async {
    try {
      return Success(_mapStatus(await platform.status()));
    } on Failure catch (failure) {
      return FailureResult(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MicrophonePermissionService: checkPermission failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(MicrophonePermissionFailure());
    }
  }

  @override
  Future<Result<MicrophonePermissionStatus>> requestPermission() async {
    try {
      return Success(_mapStatus(await platform.request()));
    } on Failure catch (failure) {
      return FailureResult(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MicrophonePermissionService: requestPermission failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(MicrophonePermissionFailure());
    }
  }

  @override
  Future<Result<void>> openAppSettings() async {
    try {
      final opened = await platform.openAppSettings();
      if (!opened) {
        return const FailureResult(MicrophoneSettingsFailure());
      }
      return const Success(null);
    } on Failure catch (failure) {
      return FailureResult(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MicrophonePermissionService: openAppSettings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(MicrophoneSettingsFailure());
    }
  }

  MicrophonePermissionStatus _mapStatus(ph.PermissionStatus status) {
    if (status.isGranted) return MicrophonePermissionStatus.granted;
    if (status.isRestricted) return MicrophonePermissionStatus.restricted;
    if (status.isPermanentlyDenied) {
      return MicrophonePermissionStatus.permanentlyDenied;
    }
    return MicrophonePermissionStatus.denied;
  }
}
