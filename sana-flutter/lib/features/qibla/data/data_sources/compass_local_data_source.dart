import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';

abstract interface class CompassLocalDataSource {
  Future<bool> hasCompassSensor();

  Stream<CompassSensorData> onCompassChanged();
}
