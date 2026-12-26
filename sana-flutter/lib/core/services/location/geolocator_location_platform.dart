import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/services/location/location_constants.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_platform.dart';
import 'package:sana/core/services/location/location_service.dart';

typedef LocationPermissionCheck = Future<LocationPermission> Function();
typedef CurrentPositionFetch = Future<Position> Function({
  LocationSettings? locationSettings,
});
typedef PositionStreamFetch = Stream<Position> Function({
  LocationSettings? locationSettings,
});
typedef LocationServiceEnabledCheck = Future<bool> Function();
typedef OpenSettingsAction = Future<bool> Function();

class GeolocatorLocationPlatform implements LocationPlatform {
  const GeolocatorLocationPlatform({
    this.checkPermission,
    this.requestPermissionFn,
    this.getCurrentPositionFn,
    this.getPositionStream,
    this.isLocationServiceEnabledCheck,
    this.openAppSettingsFn,
    this.openLocationSettingsFn,
  });

  final LocationPermissionCheck? checkPermission;
  final LocationPermissionCheck? requestPermissionFn;
  final CurrentPositionFetch? getCurrentPositionFn;
  final PositionStreamFetch? getPositionStream;
  final LocationServiceEnabledCheck? isLocationServiceEnabledCheck;
  final OpenSettingsAction? openAppSettingsFn;
  final OpenSettingsAction? openLocationSettingsFn;

  @override
  Future<LocationPermissionStatus> hasPermission() async =>
      _mapStatus(await (checkPermission ?? Geolocator.checkPermission)());

  @override
  Future<LocationPermissionStatus> requestPermission() async =>
      _mapStatus(await (requestPermissionFn ?? Geolocator.requestPermission)());

  @override
  Future<bool> isLocationServiceEnabled() =>
      (isLocationServiceEnabledCheck ?? Geolocator.isLocationServiceEnabled)();

  @override
  Future<LocationFix> getCurrentPosition() async {
    final isEnabled = await isLocationServiceEnabled();
    if (!isEnabled) {
      throw const LocationFailure();
    }

    final position =
        await (getCurrentPositionFn ?? Geolocator.getCurrentPosition)(
          locationSettings: _locationSettings(timeLimit: AppDurations.s12),
        );
    return _toFix(position);
  }

  @override
  Stream<LocationFix> watchPosition() async* {
    final isEnabled = await isLocationServiceEnabled();
    if (!isEnabled) {
      throw const LocationFailure();
    }

    yield* (getPositionStream ?? Geolocator.getPositionStream)(
      locationSettings: _locationSettings(
        distanceFilter: LocationConstants.distanceFilter10m,
      ),
    ).map(_toFix);
  }

  // Use LocationManager on Android so Google Play Services never surfaces the
  // "improve location accuracy" system dialog over the app's own UI states.
  LocationSettings _locationSettings({
    int distanceFilter = 0,
    Duration? timeLimit,
  }) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilter,
        timeLimit: timeLimit,
        forceLocationManager: true,
      );
    }

    return LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: distanceFilter,
      timeLimit: timeLimit,
    );
  }

  @override
  Future<bool> openAppSettings() => (openAppSettingsFn ?? ph.openAppSettings)();

  @override
  Future<bool> openLocationSettings() =>
      (openLocationSettingsFn ?? Geolocator.openLocationSettings)();

  LocationPermissionStatus _mapStatus(LocationPermission status) =>
      switch (status) {
        LocationPermission.always ||
        LocationPermission.whileInUse => LocationPermissionStatus.granted,
        LocationPermission.deniedForever =>
          LocationPermissionStatus.permanentlyDenied,
        LocationPermission.denied ||
        LocationPermission.unableToDetermine => LocationPermissionStatus.denied,
      };

  LocationFix _toFix(Position position) => LocationFix(
    latitude: position.latitude,
    longitude: position.longitude,
    heading: position.hasHeading ? position.heading : null,
    takenAt: position.timestamp,
  );
}
