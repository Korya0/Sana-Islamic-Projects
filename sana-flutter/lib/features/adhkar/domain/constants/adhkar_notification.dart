/// Notification identity shared by every adhkar layer (the channel the
/// reminders post on and the payload the router reads back).
abstract final class AdhkarNotification {
  static const String channelId = 'adhkar_reminders';

  /// Payload prefix: `adhkar/<categoryKey>`.
  static const String payloadPrefix = 'adhkar/';

  static String payloadFor(String categoryKey) => '$payloadPrefix$categoryKey';

  /// The category key carried by a notification payload, if any.
  static String? categoryKeyFrom(String? payload) {
    if (payload == null || !payload.startsWith(payloadPrefix)) return null;
    final key = payload.substring(payloadPrefix.length);
    return key.isEmpty ? null : key;
  }
}
