/// Channel, method, and payload strings for the volume-buttons bridge.
///
/// The Android side mirrors these literals in `MainActivity.kt`
/// (channel `sana/volume_buttons`); keep the two in sync.
abstract final class VolumeButtonsKeys {
  static const String channelName = 'sana/volume_buttons';
  static const String setEnabledMethod = 'setEnabled';
  static const String onVolumeButtonMethod = 'onVolumeButton';
  static const String upArgument = 'up';
  static const String downArgument = 'down';
}
