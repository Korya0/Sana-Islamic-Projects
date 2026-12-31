import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

/// Opens OS settings screens (app/location/notification). Not feature-specific.
abstract interface class AppSettingsService {
  Future<Result<void>> openAppSettings();

  Future<Result<void>> openLocationSettings();

  Future<Result<void>> openNotificationSettings();
}

final class DefaultAppSettingsService implements AppSettingsService {
  const DefaultAppSettingsService(this._logger);

  final AppLogger _logger;

  @override
  Future<Result<void>> openAppSettings() async {
    try {
      final opened = await ph.openAppSettings();
      if (!opened) {
        return const FailureResult(UnknownFailure());
      }
      return const Success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'AppSettingsService: openAppSettings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> openLocationSettings() async {
    try {
      final opened = await Geolocator.openLocationSettings();
      if (!opened) {
        return const FailureResult(LocationFailure());
      }
      return const Success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'AppSettingsService: openLocationSettings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(LocationFailure());
    }
  }

  @override
  Future<Result<void>> openNotificationSettings() async {
    // Generic fallback: opens the app settings screen.
    return openAppSettings();
  }
}
