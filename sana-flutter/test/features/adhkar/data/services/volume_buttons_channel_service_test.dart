import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/data/constants/volume_buttons_keys.dart';
import 'package:sana/features/adhkar/data/services/volume_buttons_channel_service.dart';
import 'package:sana/features/adhkar/domain/services/volume_direction.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(VolumeButtonsKeys.channelName);
  late List<MethodCall> calls;
  late VolumeButtonsChannelService service;

  setUp(() {
    calls = <MethodCall>[];
    service = VolumeButtonsChannelService(channel);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await service.dispose();
  });

  Future<void> sendNativeCall(Object? args) {
    return TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          VolumeButtonsKeys.channelName,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(VolumeButtonsKeys.onVolumeButtonMethod, args),
          ),
          (_) {},
        );
  }

  test('setEnabled forwards the flag to the native bridge', () async {
    await service.setEnabled(true);
    await service.setEnabled(false);

    expect(calls.map((call) => (call.method, call.arguments)), [
      (VolumeButtonsKeys.setEnabledMethod, true),
      (VolumeButtonsKeys.setEnabledMethod, false),
    ]);
  });

  test('up/down payloads become VolumeDirection events', () async {
    final events = expectLater(
      service.events,
      emitsInOrder([VolumeDirection.up, VolumeDirection.down]),
    );

    await sendNativeCall(VolumeButtonsKeys.upArgument);
    await sendNativeCall(VolumeButtonsKeys.downArgument);
    await events;
  });

  test('unknown payloads are ignored', () async {
    final events = expectLater(service.events, emits(VolumeDirection.up));

    await sendNativeCall('sideways');
    await sendNativeCall(VolumeButtonsKeys.upArgument);
    await events;
  });
}
