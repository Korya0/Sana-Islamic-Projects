import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_service.dart';

/// Platform-facing boundary for [LocationServiceImpl] so tests can stub
/// location and permission behavior without touching hardware plugins.
abstract interface class LocationPlatform {
  Future<LocationPermissionStatus> hasPermission();

  Future<LocationPermissionStatus> requestPermission();

  Future<bool> isLocationServiceEnabled();

  Future<LocationFix> getCurrentPosition();

  Stream<LocationFix> watchPosition();

  Future<bool> openAppSettings();

  Future<bool> openLocationSettings();
}
