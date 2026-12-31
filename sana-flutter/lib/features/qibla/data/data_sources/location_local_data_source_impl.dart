import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/data/data_sources/location_local_data_source.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';

class LocationLocalDataSourceImpl implements LocationLocalDataSource {
  LocationLocalDataSourceImpl(this._locationService);

  final LocationService _locationService;

  QiblaLocation _toLocation(LocationFix fix) =>
      QiblaLocation(latitude: fix.latitude, longitude: fix.longitude);

  @override
  Future<Result<QiblaLocation>> getCurrentLocation() async {
    final result = await _locationService.getCurrentLocation();
    return switch (result) {
      Success(:final value) => Success(_toLocation(value)),
      FailureResult(:final failure) => FailureResult(failure),
    };
  }

  @override
  Stream<Result<QiblaLocation>> onLocationChanged() =>
      _locationService.watchLocation().map(
        (result) => switch (result) {
          Success(:final value) => Success(_toLocation(value)),
          FailureResult(:final failure) => FailureResult(failure),
        },
      );
}
