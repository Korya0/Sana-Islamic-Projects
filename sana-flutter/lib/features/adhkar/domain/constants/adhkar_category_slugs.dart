/// Bundled category slugs (the `key` values in `categories.json`).
///
/// These are wire/data identifiers, not display text: the Arabic titles
/// live in the bundled JSON, these strings only route and classify.
abstract final class AdhkarCategorySlugs {
  static const String morningEvening = 'morning_evening';
  static const String afterPrayer = 'after_prayer';
  static const String sleep = 'sleep';
  static const String wakingUp = 'waking_up';
  static const String mosque = 'mosque';
  static const String clothes = 'clothes';
  static const String prayerSupplications = 'prayer_supplications';

  static const List<String> all = [
    morningEvening,
    afterPrayer,
    sleep,
    wakingUp,
    mosque,
    clothes,
    prayerSupplications,
  ];
}
