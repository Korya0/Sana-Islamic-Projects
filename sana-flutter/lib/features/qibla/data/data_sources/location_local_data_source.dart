import 'package:sana/core/error/result.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';

abstract interface class LocationLocalDataSource {
  Future<Result<QiblaLocation>> getCurrentLocation();

  Stream<Result<QiblaLocation>> onLocationChanged();
}
