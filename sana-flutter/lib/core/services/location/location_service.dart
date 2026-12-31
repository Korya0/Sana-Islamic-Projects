import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_fix.dart';

enum LocationPermissionStatus { granted, denied, permanentlyDenied }

/// Shared location and permission abstraction used by Qibla and future features.
abstract interface class LocationService {
  Future<Result<LocationPermissionStatus>> checkPermission();

  Future<Result<LocationPermissionStatus>> requestPermission();

  Future<Result<bool>> isLocationServiceEnabled();

  Future<Result<LocationFix>> getCurrentLocation();

  Stream<Result<LocationFix>> watchLocation();

  Future<Result<void>> openAppSettings();

  Future<Result<void>> openLocationSettings();
}
