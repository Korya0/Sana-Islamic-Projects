import 'package:flutter/material.dart';

import 'package:sana/core/utils/helpers/minutes_of_day.dart';

/// Shows the time picker for a minutes-since-midnight [initial] value (or the
/// current time when null) and returns the picked value in the same shape,
/// or null when dismissed.
Future<int?> pickMinutesOfDay(BuildContext context, {int? initial}) async {
  final picked = await showTimePicker(
    context: context,
    initialTime: initial == null
        ? TimeOfDay.now()
        : TimeOfDay(
            hour: MinutesOfDay.hour(initial),
            minute: MinutesOfDay.minute(initial),
          ),
  );
  return picked == null ? null : MinutesOfDay.of(picked.hour, picked.minute);
}

/// The localized clock text of a minutes-since-midnight value.
String formatMinutesOfDay(BuildContext context, int minutes) => TimeOfDay(
  hour: MinutesOfDay.hour(minutes),
  minute: MinutesOfDay.minute(minutes),
).format(context);
