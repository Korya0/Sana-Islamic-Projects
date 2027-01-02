import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';

/// Dedicated fake repository for the Qibla integration test (cannot import
/// the shared FakeQiblaRepository from test/helpers inside integration_test).
class _FakeIntegrationQiblaRepository implements QiblaRepository {
  @override
  Future<Result<bool>> hasCompassSensor() async => const Success(true);

  @override
  Future<Result<LocationPermissionStatus>> checkLocationPermission() async =>
      const Success(LocationPermissionStatus.granted);

  @override
  Future<Result<LocationPermissionStatus>> requestLocationPermission() async =>
      const Success(LocationPermissionStatus.granted);

  @override
  Future<Result<bool>> isLocationServiceEnabled() async => const Success(true);

  @override
  Future<Result<QiblaEntity>> calculateQiblaDirection() async => const Success(
    QiblaEntity(
      direction: 136,
      location: QiblaLocation(latitude: 30.0444, longitude: 31.2357),
    ),
  );

  @override
  Stream<Result<CompassSensorData>> getCompassStream() =>
      Stream<Result<CompassSensorData>>.value(
        const Success(CompassSensorData(heading: 136, tilt: 0)),
      );

  @override
  Stream<Result<QiblaLocation>> getLocationStream() =>
      const Stream<Result<QiblaLocation>>.empty();

  @override
  Future<Result<void>> openAppSettings() async => const Success(null);

  @override
  Future<Result<void>> openLocationSettings() async => const Success(null);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    getIt.reset();
  });

  tearDown(() {
    getIt.reset();
  });

  testWidgets('navigates from home qibla card to QiblaView and back', (
    tester,
  ) async {
    // initDependencies() registers GetIt dependencies without mutating
    // ErrorWidget.builder (unlike AppInitializer.initialize(), which changes
    // ErrorWidget.builder and fails the framework check in tearDown).
    await initDependencies();

    final repository = _FakeIntegrationQiblaRepository();
    await getIt.unregister<QiblaRepository>();
    getIt.registerSingleton<QiblaRepository>(repository);

    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    expect(find.text('القبلة'), findsOneWidget);

    await tester.tap(find.text('القبلة'));
    await tester.pumpAndSettle();

    expect(find.text('أنت تواجه القبلة'), findsOneWidget);
    expect(find.textContaining('كم'), findsOneWidget);

    // Navigate back to Home via the back button and verify it is visible.
    await tester.tap(find.byTooltip('رجوع'));
    await tester.pumpAndSettle();

    expect(find.text('الأذكار'), findsOneWidget);
  });
}
