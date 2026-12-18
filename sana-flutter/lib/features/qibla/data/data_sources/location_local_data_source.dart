import 'package:sana/features/qibla/data/models/location_model.dart';

abstract interface class LocationLocalDataSource {
  Future<LocationModel> getCurrentLocation();

  Stream<LocationModel> onLocationChanged();
}
