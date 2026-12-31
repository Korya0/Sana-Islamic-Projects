import 'dart:async';

import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_service.dart';

/// In-memory fake for [LocationService] used by location-related tests.
class FakeLocationService implements LocationService {
  LocationPermissionStatus permissionStatus = LocationPermissionStatus.granted;
  bool isLocationEnabled = true;
  Result<LocationFix> currentLocation = Success(
    LocationFix(latitude: 30.0444, longitude: 31.2357, takenAt: DateTime(2026)),
  );
  final locationController = StreamController<Result<LocationFix>>.broadcast();

  @override
  Future<Result<LocationPermissionStatus>> checkPermission() async =>
      Success(permissionStatus);

  @override
  Future<Result<LocationPermissionStatus>> requestPermission() async =>
      Success(permissionStatus);

  @override
  Future<Result<bool>> isLocationServiceEnabled() async =>
      Success(isLocationEnabled);

  @override
  Future<Result<LocationFix>> getCurrentLocation() async => currentLocation;

  @override
  Stream<Result<LocationFix>> watchLocation() => locationController.stream;

  @override
  Future<Result<void>> openAppSettings() async => const Success(null);

  @override
  Future<Result<void>> openLocationSettings() async => const Success(null);

  Future<void> dispose() async {
    await locationController.close();
  }
}
