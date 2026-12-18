import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/data/data_sources/location_local_data_source.dart';
import 'package:sana/features/qibla/data/models/location_model.dart';

class LocationLocalDataSourceImpl implements LocationLocalDataSource {
  LocationLocalDataSourceImpl(this._locationService);

  final LocationService _locationService;

  @override
  Future<LocationModel> getCurrentLocation() async {
    final result = await _locationService.getCurrentLocation();
    return switch (result) {
      Success(:final value) => LocationModel(
        latitude: value.latitude,
        longitude: value.longitude,
      ),
      FailureResult(:final failure) => throw failure,
    };
  }

  @override
  Stream<LocationModel> onLocationChanged() =>
      _locationService.watchLocation().map(
        (fix) =>
            LocationModel(latitude: fix.latitude, longitude: fix.longitude),
      );
}
