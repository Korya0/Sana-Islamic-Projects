import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';

abstract interface class LocationLocalDataSource {
  Future<QiblaLocation> getCurrentLocation();

  Stream<QiblaLocation> onLocationChanged();
}
