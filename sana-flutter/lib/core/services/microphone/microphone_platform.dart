import 'package:permission_handler/permission_handler.dart' as ph;

abstract interface class MicrophonePlatform {
  Future<ph.PermissionStatus> status();

  Future<ph.PermissionStatus> request();

  Future<bool> openAppSettings();
}
