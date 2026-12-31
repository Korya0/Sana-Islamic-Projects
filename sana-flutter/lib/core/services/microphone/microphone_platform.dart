import 'package:permission_handler/permission_handler.dart';

/// Platform-facing boundary for [MicrophonePermissionServiceImpl] so tests can
/// stub permission and app-settings behavior without touching the plugin.
abstract interface class MicrophonePlatform {
  Future<PermissionStatus> status();

  Future<PermissionStatus> request();
}
