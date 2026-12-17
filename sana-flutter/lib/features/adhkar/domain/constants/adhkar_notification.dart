/// Notification identity shared by every adhkar layer (the channel the
/// reminders post on and the payload the router reads back).
abstract final class AdhkarNotification {
  static const String channelId = 'adhkar_reminders';

  /// Payload prefix: `adhkar/<categoryKey>`.
  static const String payloadPrefix = 'adhkar/';

  static String payloadFor(String categoryKey) => '$payloadPrefix$categoryKey';
}
