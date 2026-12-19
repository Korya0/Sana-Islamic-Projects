/// Tasbih reminder identity shared by the scheduler and the router
/// (spec Part 5).
abstract final class TasbeehNotification {
  static const String channelId = 'tasbeeh_reminders';

  /// Payload prefix: `tasbeeh/reminder`.
  static const String payload = 'tasbeeh/reminder';

  /// One block for the daily reminder and one exact id for its follow-up.
  static const int mainId = 900000;
  static const int followUpId = 900001;

  /// The follow-up goes out two hours after the first reminder.
  static const int followUpHours = 2;
}
