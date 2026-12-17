import 'dart:async';

import 'package:flutter/services.dart';

import 'package:sana/features/adhkar/data/constants/volume_buttons_keys.dart';
import 'package:sana/features/adhkar/domain/services/volume_buttons_service.dart';
import 'package:sana/features/adhkar/domain/services/volume_direction.dart';

/// [VolumeButtonsService] over a [MethodChannel] to the owned Android
/// bridge in `MainActivity` (old-app D-023 pattern). On platforms without
/// the bridge every call degrades to a no-op.
final class VolumeButtonsChannelService implements VolumeButtonsService {
  VolumeButtonsChannelService([
    MethodChannel channel = const MethodChannel(VolumeButtonsKeys.channelName),
  ]) : _channel = channel {
    _channel.setMethodCallHandler(_onCall);
  }

  final MethodChannel _channel;
  final StreamController<VolumeDirection> _controller =
      StreamController<VolumeDirection>.broadcast();

  @override
  Stream<VolumeDirection> get events => _controller.stream;

  @override
  Future<void> setEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>(
        VolumeButtonsKeys.setEnabledMethod,
        enabled,
      );
    } on MissingPluginException {
      // No native bridge on this platform (e.g. web/desktop debug runs).
      return;
    } on PlatformException {
      // The bridge rejected the call (e.g. the activity is not ready yet);
      // counting stays off until the next successful sync.
      return;
    }
  }

  Future<dynamic> _onCall(MethodCall call) async {
    if (call.method != VolumeButtonsKeys.onVolumeButtonMethod ||
        _controller.isClosed) {
      return null;
    }
    final direction = switch (call.arguments) {
      VolumeButtonsKeys.upArgument => VolumeDirection.up,
      VolumeButtonsKeys.downArgument => VolumeDirection.down,
      _ => null,
    };
    if (direction != null) _controller.add(direction);
    return null;
  }

  @override
  Future<void> dispose() async {
    _channel.setMethodCallHandler(null);
    await _controller.close();
  }
}
