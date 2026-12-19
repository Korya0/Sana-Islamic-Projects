/// JSON field names of the persisted tasbeeh payload.
abstract final class TasbeehKeys {
  static const String itemsField = 'items';
  static const String selectedIdField = 'selectedId';
  static const String idField = 'id';
  static const String textField = 'text';
  static const String targetCountField = 'targetCount';
  static const String countField = 'count';
  static const String todayCountField = 'todayCount';
  static const String bestDayCountField = 'bestDayCount';
  static const String streakDaysField = 'streakDays';
  static const String lastCountedDateField = 'lastCountedDate';
  static const String lastPositiveDateField = 'lastPositiveDate';

  static const String reminderEnabledField = 'enabled';
  static const String reminderMinutesField = 'minutesOfDay';
  static const String reminderManualOffField = 'manualOff';
}
