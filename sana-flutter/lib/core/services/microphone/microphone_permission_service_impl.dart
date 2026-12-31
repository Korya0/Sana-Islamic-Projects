import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

typedef MicrophonePermissionCheck = Future<ph.PermissionStatus> Function();

class MicrophonePermissionServiceImpl implements MicrophonePermissionService {
  const MicrophonePermissionServiceImpl({
    required this.logger,
    MicrophonePermissionCheck? checkPermission,
    MicrophonePermissionCheck? requestPermission,
  }) : _checkPermission = checkPermission ?? _defaultCheckPermission,
       _requestPermission = requestPermission ?? _defaultRequestPermission;

  final AppLogger logger;
  final MicrophonePermissionCheck _checkPermission;
  final MicrophonePermissionCheck _requestPermission;

  static Future<ph.PermissionStatus> _defaultCheckPermission() =>
      ph.Permission.microphone.status;

  static Future<ph.PermissionStatus> _defaultRequestPermission() =>
      ph.Permission.microphone.request();

  @override
  Future<Result<MicrophonePermissionStatus>> checkPermission() async {
    try {
      return Success(_mapStatus(await _checkPermission()));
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
      return Success(_mapStatus(await _requestPermission()));
    } on Object catch (error, stackTrace) {
      logger.error(
        'MicrophonePermissionService: requestPermission failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(MicrophonePermissionFailure());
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
