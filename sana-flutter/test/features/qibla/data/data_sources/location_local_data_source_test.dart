import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/features/qibla/data/data_sources/location_local_data_source_impl.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';

import '../../../../helpers/fake_location_service.dart';

void main() {
  late FakeLocationService locationService;
  late LocationLocalDataSourceImpl dataSource;

  setUp(() {
    locationService = FakeLocationService();
    dataSource = LocationLocalDataSourceImpl(locationService);
  });

  tearDown(() async {
    await locationService.dispose();
  });

  group('getCurrentLocation', () {
    test('returns QiblaLocation from the location fix', () async {
      final result = await dataSource.getCurrentLocation();

      expect(result, isA<Success<QiblaLocation>>());
      final location = (result as Success<QiblaLocation>).value;
      expect(location.latitude, 30.0444);
      expect(location.longitude, 31.2357);
    });

    test('returns the failure when the service fails', () async {
      locationService.currentLocation = const FailureResult(LocationFailure());

      final result = await dataSource.getCurrentLocation();

      expect(result, isA<FailureResult<QiblaLocation>>());
      expect(
        (result as FailureResult<QiblaLocation>).failure,
        isA<LocationFailure>(),
      );
    });
  });

  group('onLocationChanged', () {
    test('emits QiblaLocation from the watch stream', () async {
      final future = dataSource.onLocationChanged().first;
      locationService.locationController.add(
        Success(
          LocationFix(
            latitude: 21.4225,
            longitude: 39.8262,
            takenAt: DateTime(2026),
          ),
        ),
      );

      final result = await future;
      expect(result, isA<Success<QiblaLocation>>());
      final location = (result as Success<QiblaLocation>).value;
      expect(location.latitude, 21.4225);
      expect(location.longitude, 39.8262);
    });

    test('emits subsequent fixes as they arrive', () async {
      final future = dataSource.onLocationChanged().take(2).toList();
      locationService.locationController.add(
        Success(
          LocationFix(
            latitude: 21.4225,
            longitude: 39.8262,
            takenAt: DateTime(2026),
          ),
        ),
      );
      locationService.locationController.add(
        Success(
          LocationFix(
            latitude: 30.0444,
            longitude: 31.2357,
            takenAt: DateTime(2026),
          ),
        ),
      );

      final results = await future;
      expect(results.length, 2);
      expect((results[0] as Success<QiblaLocation>).value.latitude, 21.4225);
      expect((results[1] as Success<QiblaLocation>).value.latitude, 30.0444);
    });
  });
}
