import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/services/microphone/microphone_permission_service_impl.dart';
import 'package:sana/core/services/microphone/microphone_platform.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

class _FakeMicrophonePlatform implements MicrophonePlatform {
  ph.PermissionStatus statusValue = ph.PermissionStatus.denied;
  ph.PermissionStatus requestValue = ph.PermissionStatus.granted;
  bool openSettingsValue = true;
  Object? statusError;
  Object? requestError;
  Object? settingsError;

  @override
  Future<ph.PermissionStatus> status() async {
    if (statusError != null) throw statusError!;
    return statusValue;
  }

  @override
  Future<ph.PermissionStatus> request() async {
    if (requestError != null) throw requestError!;
    return requestValue;
  }

  @override
  Future<bool> openAppSettings() async {
    if (settingsError != null) throw settingsError!;
    return openSettingsValue;
  }
}

void main() {
  late _FakeMicrophonePlatform platform;
  late MicrophonePermissionServiceImpl service;

  setUp(() {
    platform = _FakeMicrophonePlatform();
    service = MicrophonePermissionServiceImpl(
      logger: AppLogger(),
      platform: platform,
    );
  });

  test('checkPermission maps every platform status accurately', () async {
    final cases = <ph.PermissionStatus, MicrophonePermissionStatus>{
      ph.PermissionStatus.granted: MicrophonePermissionStatus.granted,
      ph.PermissionStatus.denied: MicrophonePermissionStatus.denied,
      ph.PermissionStatus.permanentlyDenied:
          MicrophonePermissionStatus.permanentlyDenied,
      ph.PermissionStatus.restricted: MicrophonePermissionStatus.restricted,
    };

    for (final entry in cases.entries) {
      platform.statusValue = entry.key;
      final result = await service.checkPermission();
      expect(result, isA<Success<MicrophonePermissionStatus>>());
      expect(
        (result as Success<MicrophonePermissionStatus>).value,
        entry.value,
      );
    }
  });

  test(
    'checkPermission returns MicrophonePermissionFailure on error',
    () async {
      platform.statusError = Exception('boom');

      final result = await service.checkPermission();

      expect(result, isA<FailureResult<MicrophonePermissionStatus>>());
      expect(
        (result as FailureResult<MicrophonePermissionStatus>).failure,
        isA<MicrophonePermissionFailure>(),
      );
    },
  );

  test('requestPermission returns mapped status on success', () async {
    platform.requestValue = ph.PermissionStatus.permanentlyDenied;

    final result = await service.requestPermission();

    expect(result, isA<Success<MicrophonePermissionStatus>>());
    expect(
      (result as Success<MicrophonePermissionStatus>).value,
      MicrophonePermissionStatus.permanentlyDenied,
    );
  });

  test(
    'requestPermission returns MicrophonePermissionFailure on error',
    () async {
      platform.requestError = Exception('request failed');

      final result = await service.requestPermission();

      expect(result, isA<FailureResult<MicrophonePermissionStatus>>());
      expect(
        (result as FailureResult<MicrophonePermissionStatus>).failure,
        isA<MicrophonePermissionFailure>(),
      );
    },
  );

  test('openAppSettings returns Success when platform returns true', () async {
    platform.openSettingsValue = true;

    final result = await service.openAppSettings();

    expect(result, isA<Success<void>>());
  });

  test('openAppSettings returns failure when platform returns false', () async {
    platform.openSettingsValue = false;

    final result = await service.openAppSettings();

    expect(result, isA<FailureResult<void>>());
    expect(
      (result as FailureResult<void>).failure,
      isA<MicrophoneSettingsFailure>(),
    );
  });

  test('openAppSettings returns failure when platform throws', () async {
    platform.settingsError = Exception('cannot open');

    final result = await service.openAppSettings();

    expect(result, isA<FailureResult<void>>());
    expect(
      (result as FailureResult<void>).failure,
      isA<MicrophoneSettingsFailure>(),
    );
  });
}
