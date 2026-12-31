import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/services/microphone/microphone_permission_service_impl.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

void main() {
  late MicrophonePermissionServiceImpl service;
  late Future<ph.PermissionStatus> Function() check;
  late Future<ph.PermissionStatus> Function() request;

  setUp(() {
    check = () async => ph.PermissionStatus.denied;
    request = () async => ph.PermissionStatus.granted;
    service = MicrophonePermissionServiceImpl(
      logger: AppLogger(),
      checkPermission: () => check(),
      requestPermission: () => request(),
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
      check = () async => entry.key;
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
      check = () async => throw Exception('boom');

      final result = await service.checkPermission();

      expect(result, isA<FailureResult<MicrophonePermissionStatus>>());
      expect(
        (result as FailureResult<MicrophonePermissionStatus>).failure,
        isA<MicrophonePermissionFailure>(),
      );
    },
  );

  test('requestPermission returns mapped status on success', () async {
    request = () async => ph.PermissionStatus.permanentlyDenied;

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
      request = () async => throw Exception('request failed');

      final result = await service.requestPermission();

      expect(result, isA<FailureResult<MicrophonePermissionStatus>>());
      expect(
        (result as FailureResult<MicrophonePermissionStatus>).failure,
        isA<MicrophonePermissionFailure>(),
      );
    },
  );
}
